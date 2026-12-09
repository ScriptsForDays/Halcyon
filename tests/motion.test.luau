-- Springs: they move over frames, can be sent somewhere new part-way, land
-- exactly on their goal, and stop listening for frames once they are there.
-- Also who decides whether anything animates at all.

local Motion = Halcyon.Internal.Motion
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local function listeners()
	return #RunService.PreRender.list
end

-- A value that follows a goal.
Stub.manualFrames = true
local seen = {}
local follower = Motion.follow(0, function(value)
	table.insert(seen, value)
end)
Stub.equal(listeners(), 0, "a spring at rest listens to no frames")
follower:to(1)
Stub.equal(listeners(), 1, "a moving spring listens to frames")
Stub.frame()
Stub.check(seen[#seen] > 0 and seen[#seen] < 1, "one frame in, the value is part-way")
local early = seen[#seen]
Stub.frame()
Stub.check(seen[#seen] > early, "the value keeps moving toward the goal")

-- Sent back part-way, it turns round without jumping.
local before = seen[#seen]
follower:to(0)
Stub.frame()
Stub.check(math.abs(seen[#seen] - before) < 0.2, "a new goal part-way does not jump the value")
for _ = 1, 400 do
	Stub.frame()
end
Stub.equal(seen[#seen], 0, "the spring lands exactly on its goal")
Stub.equal(listeners(), 0, "a settled spring lets go of the frame event")

-- Two springs share one listener.
local other = Motion.follow(0, function() end)
follower:to(1)
other:to(1)
Stub.equal(listeners(), 1, "springs share one frame listener")
other:Destroy()
follower:snap(1)
Stub.frame()
Stub.equal(listeners(), 0, "a destroyed spring and a snapped one stop the listener")
Stub.equal(seen[#seen], 1, "snap puts the value on the goal at once")

-- A property that follows a goal.
local frame = Instance.new("Frame")
frame.Position = UDim2.fromOffset(0, 0)
Motion.spring(frame, "Position", UDim2.fromOffset(100, 0))
Stub.frame()
Stub.check(frame.Position.X.Offset > 0 and frame.Position.X.Offset < 100, "a property spring moves the property part-way")
Motion.tween(frame, nil, { Position = UDim2.fromOffset(40, 0) })
Stub.frame()
Stub.equal(frame.Position, UDim2.fromOffset(40, 0), "writing the property another way stops its spring")
Stub.equal(listeners(), 0, "and the listener goes with it")
Stub.manualFrames = false

Motion.spring(frame, "Position", UDim2.fromOffset(100, 0))
Stub.flush()
Stub.equal(frame.Position, UDim2.fromOffset(100, 0), "a property spring lands exactly on its goal")
frame.BackgroundColor3 = Color3.new(0, 0, 0)
Motion.spring(frame, "BackgroundColor3", Color3.new(1, 0.5, 0))
Stub.flush()
Stub.equal(frame.BackgroundColor3, Color3.new(1, 0.5, 0), "colours spring too")

-- The toggle's thumb: two presses in a row end where the second one says.
local window = Halcyon:CreateWindow({ Title = "Motion", Folder = "MotionTest" })
local section = window:Tab({ Title = "Movement" }):Section({ Title = "Controls" })
local toggle = section:Toggle({ Title = "Fly" })
local thumb = Stub.byName(toggle.Frame, "Thumb")
local restOff, width = thumb.Position.X.Offset, thumb.Size.X.Offset
Stub.manualFrames = true
toggle.Frame.Activated:Fire()
Stub.frame()
Stub.frame()
Stub.frame()
Stub.check(thumb.Position.X.Offset > restOff, "the thumb is on its way after a press")
Stub.check(thumb.Size.X.Offset > width, "the thumb stretches while it moves fast")
toggle.Frame.Activated:Fire()
Stub.equal(toggle:Get(), false, "a second press part-way switches it back off")
Stub.manualFrames = false
Stub.flush()
Stub.equal(thumb.Position.X.Offset, restOff, "the thumb comes back to rest where off is")
Stub.equal(thumb.Size.X.Offset, width, "the thumb is its own width again at rest")
Stub.equal(listeners(), 0, "nothing listens once the thumb has settled")

-- Holding the row squashes the thumb; letting go anywhere releases it.
local UserInputService = game:GetService("UserInputService")
local press = { UserInputType = Enum.UserInputType.MouseButton1, Position = Vector3.zero }
local inputs = Stub.inputConnections()
toggle.Frame.InputBegan:Fire(press, false)
Stub.flush()
Stub.check(thumb.Size.X.Offset > width, "the thumb widens while the row is held")
UserInputService.InputEnded:Fire(press, false)
Stub.flush()
Stub.equal(thumb.Size.X.Offset, width, "the thumb goes back when the press ends")
Stub.equal(Stub.inputConnections(), inputs, "the press leaves no input connection behind")

-- Who decides. The hub's option is the default, Roblox's reduced motion
-- setting beats it, and the player's own choice beats both.
Stub.equal(Motion.reduced, false, "motion is on unless something says otherwise")
window:Unload()
window = Halcyon:CreateWindow({ Title = "Motion", Folder = "MotionTest", Animations = false })
Stub.equal(Motion.reduced, true, "Animations = false is read when the window is made")
Stub.equal(window:Get("Animations"), false, "and the Animations switch reports it")
window:Unload()
window = Halcyon:CreateWindow({ Title = "Motion", Folder = "MotionTest", Motion = "Off" })
Stub.equal(Motion.reduced, true, 'Motion = "Off" means the same')
window:Unload()
window = Halcyon:CreateWindow({ Title = "Motion", Folder = "MotionTest", Motion = "Bouncy" })
Stub.equal(Motion.reduced, false, "a window made without it turns motion back on")
Stub.equal(Motion.style, "Bouncy", "the Motion option picks the style")

GuiService.ReducedMotionEnabled = true
Stub.flush()
Stub.equal(Motion.reduced, true, "Roblox's reduced motion setting turns motion off")
local quiet = Motion.follow(0, function() end)
quiet:to(1)
Stub.equal(listeners(), 0, "with motion off a spring goes straight to its goal")
window:SetReducedMotion(false)
Stub.equal(Motion.reduced, false, "the player's own choice beats Roblox's setting")
GuiService.ReducedMotionEnabled = false
Stub.flush()

-- The choice is saved, and only a choice: a player who never touched the
-- setting still follows the hub.
window:SetReducedMotion(true)
window:Unload()
window = Halcyon:CreateWindow({ Title = "Motion", Folder = "MotionTest" })
Stub.equal(Motion.reduced, true, "a saved choice to reduce motion comes back")
window:SetReducedMotion(false)
window:Unload()
window = Halcyon:CreateWindow({ Title = "Motion", Folder = "MotionTest", Animations = false })
Stub.equal(Motion.reduced, false, "a saved choice to keep motion beats the hub's option")
window:Unload()

-- Motion turned off part-way finishes what was moving.
window = Halcyon:CreateWindow({ Title = "Motion", Folder = "MotionFresh" })
Stub.manualFrames = true
local moving = Motion.follow(0, function(value)
	seen[1] = value
end)
moving:to(1)
Stub.frame()
window:SetReducedMotion(true)
Stub.equal(seen[1], 1, "turning motion off puts a moving spring on its goal")
Stub.equal(listeners(), 0, "and stops the frame listener")
Stub.manualFrames = false
window:SetReducedMotion(false)
window:Unload()

-- A slider's fill and knob glide to a value set from code, land exactly on
-- it, and follow a drag with no lag.
window = Halcyon:CreateWindow({ Title = "Motion", Folder = "MotionSlider", SavePreferences = false })
local sliders = window:Tab({ Title = "Movement" }):Section({ Title = "Speed" })
local slider = sliders:Slider({ Title = "Walk speed", Min = 0, Max = 100, Default = 0 })
local knob, fill = Stub.byName(slider.Frame, "Knob"), Stub.byName(slider.Frame, "Fill")
Stub.equal(knob.Position.X.Scale, 0, "the knob starts where the default is, with no motion")
Stub.manualFrames = true
slider:Set(80)
Stub.equal(slider:Get(), 80, "the value changes at once")
Stub.frame()
Stub.check(knob.Position.X.Scale > 0 and knob.Position.X.Scale < 0.8, "the knob is on its way a frame later")
Stub.check(fill.Size.X.Scale > 0 and fill.Size.X.Scale < 0.8, "and so is the fill")
slider:Set(20)
Stub.manualFrames = false
Stub.flush()
Stub.equal(knob.Position.X.Scale, 0.2, "a second Set part-way ends on the second value")
Stub.equal(fill.Size.X.Scale, 0.2, "the fill ends there too")

local rail = Stub.byName(slider.Frame, "Rail")
Stub.place(rail, 100, 100, 200, 4)
Stub.manualFrames = true
Stub.drag(Stub.byName(slider.Frame, "Track"), Vector2.new(120, 102), { Vector2.new(200, 102), Vector2.new(260, 102) }, function(point)
	Stub.equal(knob.Position.X.Scale, (point.X - 100) / 200, "while dragged the knob is under the pointer, not behind it")
end)
Stub.manualFrames = false
Stub.flush()
Stub.equal(slider:Get(), 80, "the drag ends on the value under the pointer")
Stub.equal(listeners(), 0, "nothing listens once the slider has settled")
window:Unload()
