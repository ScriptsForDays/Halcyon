-- Timings and springs for the whole library.
--
-- A tween has a fixed length and suits a change nothing interrupts: a fade, a
-- panel arriving. A spring has no length; it chases a goal that may move
-- while it is on its way and keeps its speed when it does, which is what a
-- thumb needs when the player presses twice in a row.
--
-- With `reduced` on, every change is applied at once and nothing animates.
-- Three things can turn it on, strongest first: the player's own choice, the
-- reduced motion setting in Roblox's menu, and the hub's Motion option.

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

-- `pace` multiplies every named tween's length and every spring's response;
-- `damping` multiplies a spring's damping, so below 1 it overshoots more.
local STYLES = {
	Snappy = { pace = 0.7, damping = 1.3 },
	Smooth = { pace = 1, damping = 1 },
	Bouncy = { pace = 1.1, damping = 0.7 },
	Off = { pace = 1, damping = 1 },
}

local Out, In = Enum.EasingDirection.Out, Enum.EasingDirection.In
local LENGTHS = {
	fast = { 0.12, Enum.EasingStyle.Quad, Out },
	base = { 0.2, Enum.EasingStyle.Quint, Out },
	slow = { 0.35, Enum.EasingStyle.Quint, Out },
	-- Overshoots a little before settling, for a tick landing.
	spring = { 0.28, Enum.EasingStyle.Back, Out },
	-- A control answering a press, something arriving, something leaving.
	press = { 0.08, Enum.EasingStyle.Quad, Out },
	enter = { 0.2, Enum.EasingStyle.Cubic, Out },
	exit = { 0.15, Enum.EasingStyle.Cubic, In },
}

local Motion = { reduced = false, style = "Smooth" }

local timings = {}
local function buildTimings()
	local pace = STYLES[Motion.style].pace
	for name, length in LENGTHS do
		timings[name] = TweenInfo.new(length[1] * pace, length[2], length[3])
	end
end
buildTimings()

-- Springs --------------------------------------------------------------------

-- How close a number must be to its goal to count as arrived: a tenth of a
-- pixel for offsets, far less for scales, colours and plain numbers.
local PIXEL, SCALE, UNIT, SHADE = 0.1, 0.0005, 0.001, 0.002

-- How a value of each type is spread into numbers and put back.
local SHAPES = {
	number = {
		precision = { UNIT },
		spread = function(value)
			return { value }
		end,
		join = function(parts)
			return parts[1]
		end,
	},
	UDim2 = {
		precision = { SCALE, PIXEL, SCALE, PIXEL },
		spread = function(value)
			return { value.X.Scale, value.X.Offset, value.Y.Scale, value.Y.Offset }
		end,
		join = function(parts)
			return UDim2.new(parts[1], parts[2], parts[3], parts[4])
		end,
	},
	UDim = {
		precision = { SCALE, PIXEL },
		spread = function(value)
			return { value.Scale, value.Offset }
		end,
		join = function(parts)
			return UDim.new(parts[1], parts[2])
		end,
	},
	Vector2 = {
		precision = { UNIT, UNIT },
		spread = function(value)
			return { value.X, value.Y }
		end,
		join = function(parts)
			return Vector2.new(parts[1], parts[2])
		end,
	},
	Color3 = {
		precision = { SHADE, SHADE, SHADE },
		spread = function(value)
			return { value.R, value.G, value.B }
		end,
		join = function(parts)
			return Color3.new(math.clamp(parts[1], 0, 1), math.clamp(parts[2], 0, 1), math.clamp(parts[3], 0, 1))
		end,
	},
}

local DEFAULT_RESPONSE, DEFAULT_DAMPING = 0.3, 0.75

local active = {}
local connection

local Spring = {}
Spring.__index = Spring

-- Moves every part one step with the exact solution for a damped spring, so
-- a long frame cannot make it overshoot or blow up. True once it has arrived.
local function advance(spring, step)
	local style = STYLES[Motion.style]
	local frequency = 2 * math.pi / (spring.response * style.pace)
	local damping = math.min(spring.damping * style.damping, 1)
	local values, speeds, goals, precision = spring.values, spring.speeds, spring.goals, spring.precision
	local arrived = true
	for index = 1, #values do
		local offset, speed = values[index] - goals[index], speeds[index]
		if damping < 1 then
			local swing = frequency * math.sqrt(1 - damping * damping)
			local decay = math.exp(-damping * frequency * step)
			local cosine, sine = math.cos(swing * step), math.sin(swing * step)
			local lean = damping * frequency / swing
			values[index] = goals[index] + decay * (offset * (cosine + lean * sine) + speed * sine / swing)
			speeds[index] = decay * (speed * (cosine - lean * sine) - offset * frequency * frequency / swing * sine)
		else
			local decay = math.exp(-frequency * step)
			local drift = speed + frequency * offset
			values[index] = goals[index] + decay * (offset + drift * step)
			speeds[index] = decay * (speed - drift * frequency * step)
		end
		local close = precision[index] or precision[1]
		if math.abs(values[index] - goals[index]) > close or math.abs(speeds[index]) > close * frequency then
			arrived = false
		end
	end
	return arrived
end

local function rest(spring)
	for index = 1, #spring.values do
		spring.values[index], spring.speeds[index] = spring.goals[index], 0
	end
end

local function sleep(spring)
	if not spring.moving then
		return
	end
	spring.moving = false
	local index = table.find(active, spring)
	if index then
		active[index] = active[#active]
		active[#active] = nil
	end
	if #active == 0 and connection then
		connection:Disconnect()
		connection = nil
	end
end

local function frame(step)
	-- A hitch (a teleport, a loading stall) should not throw a thumb across
	-- its track in one frame.
	step = math.min(step, 0.05)
	for index = #active, 1, -1 do
		local spring = active[index]
		if spring then
			if advance(spring, step) then
				rest(spring)
				sleep(spring)
			end
			spring.draw(spring)
		end
	end
end

local function wake(spring)
	if spring.moving then
		return
	end
	spring.moving = true
	table.insert(active, spring)
	if not connection then
		connection = RunService.PreRender:Connect(frame)
	end
end

local function newSpring(values, precision, draw, tuning)
	local speeds = table.create(#values, 0)
	return setmetatable({
		values = values,
		speeds = speeds,
		goals = table.clone(values),
		precision = precision,
		draw = draw,
		response = tuning and tuning.response or DEFAULT_RESPONSE,
		damping = tuning and tuning.damping or DEFAULT_DAMPING,
		moving = false,
	}, Spring)
end

local function aim(spring, goals, now)
	if spring.gone then
		return
	end
	spring.goals = goals
	if now or Motion.reduced then
		rest(spring)
		sleep(spring)
		spring.draw(spring)
	else
		wake(spring)
	end
end

-- Sends a spring made by Motion.follow to a new goal, from wherever it is.
function Spring:to(goal)
	aim(self, { goal })
end

-- Puts it on a goal with no motion, for a first draw.
function Spring:snap(goal)
	aim(self, { goal }, true)
end

function Spring:Destroy()
	self.gone = true
	sleep(self)
end

-- A number that follows a goal. `apply(value, speed)` draws it each frame it
-- moves; speed is in units a second, for a shape that stretches as it goes.
-- `tuning` may set response (seconds, roughly how long it takes) and damping
-- (1 never overshoots; lower overshoots more). Add the result to a Scope.
function Motion.follow(initial, apply, tuning)
	return newSpring({ initial }, { tuning and tuning.precision or UNIT }, function(spring)
		apply(spring.values[1], spring.speeds[1])
	end, tuning)
end

-- Springs that drive an instance's property, by instance and property name.
-- Only moving ones are kept, so nothing here outlives its motion.
local driving = {}

local function release(instance, property)
	local springs = driving[instance]
	if springs and springs[property] then
		springs[property]:Destroy()
		springs[property] = nil
		if next(springs) == nil then
			driving[instance] = nil
		end
	end
end

-- For numbers, UDim2, UDim, Vector2 and Color3; any other type is set at
-- once. A second call part-way turns toward the new goal and keeps its speed.
function Motion.spring(instance, property, goal, tuning)
	local shape = SHAPES[typeof(goal)]
	if Motion.reduced or not shape then
		release(instance, property)
		instance[property] = goal
		return
	end
	local springs = driving[instance]
	local spring = springs and springs[property]
	if not spring then
		spring = newSpring(shape.spread(instance[property]), shape.precision, function(self)
			if self.moving then
				instance[property] = shape.join(self.values)
			else
				-- The goal itself, so a settled property equals what was asked for.
				instance[property] = self.goal
				release(instance, property)
			end
		end, tuning)
		springs = springs or {}
		springs[property] = spring
		driving[instance] = springs
	end
	spring.goal = goal
	aim(spring, shape.spread(goal))
end

-- Tweens ---------------------------------------------------------------------

-- `timing` is a name from LENGTHS, or a TweenInfo for a length that depends on
-- the caller, such as a hold. nil applies the goals at once, for the first
-- draw of a control. Either way a spring on the same property lets go.
function Motion.tween(instance, timing, goals)
	if driving[instance] then
		for property in goals do
			release(instance, property)
		end
	end
	if Motion.reduced or not timing then
		for property, value in goals do
			instance[property] = value
		end
		return nil
	end
	local tweenInfo = if type(timing) == "string" then timings[timing] else timing
	local tween = TweenService:Create(instance, tweenInfo, goals)
	tween:Play()
	return tween
end

-- A tween for something on its way out: `done` runs when it ends, or at
-- once with motion off, and is where the caller destroys what left. It runs
-- on a cancelled tween too, so nothing is left half gone.
function Motion.leave(instance, timing, goals, done)
	if Motion.reduced then
		done()
		return
	end
	local tween = TweenService:Create(instance, timings[timing], goals)
	tween.Completed:Once(function()
		done()
	end)
	tween:Play()
end

-- Who decides ----------------------------------------------------------------

local playerChoice, systemReduced, hubOff = nil, false, false

local function decide()
	local reduced = if playerChoice ~= nil then playerChoice else systemReduced or hubOff
	if reduced == Motion.reduced then
		return
	end
	Motion.reduced = reduced
	if reduced then
		-- Whatever was moving finishes now.
		for index = #active, 1, -1 do
			local spring = active[index]
			rest(spring)
			sleep(spring)
			spring.draw(spring)
		end
	end
end

-- The hub's Motion option: a style name, or "Off". nil keeps the default.
function Motion.setStyle(style)
	Motion.style = if STYLES[style] then style else "Smooth"
	hubOff = Motion.style == "Off"
	buildTimings()
	decide()
end

-- The player's own choice: true reduces motion, false keeps it, nil leaves
-- the decision to Roblox's setting and the hub.
function Motion.setPlayerChoice(reduced)
	playerChoice = reduced
	decide()
end

function Motion.playerChoice()
	return playerChoice
end

-- Follows the reduced motion setting in Roblox's own menu for as long as
-- `scope` lives.
function Motion.followSystem(scope)
	local function read()
		systemReduced = GuiService.ReducedMotionEnabled == true
		decide()
	end
	scope:connect(GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"), read)
	read()
end

return Motion
