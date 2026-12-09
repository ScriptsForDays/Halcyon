-- 256 rows built at once held desktop Studio for 342 ms in one frame, so tabs
-- with Build are spread over later frames.

local Strings = require("../Core/Strings")

-- Marks a pause we asked for, to tell it from a Build that yields on its own.
local PAUSE = {}
local FRAME_BUDGET = 0.004

local Builder = {}
Builder.__index = Builder

function Builder.new(window)
	return setmetatable({ window = window, budget = FRAME_BUDGET, jobs = {}, waiting = {}, started = 0 }, Builder)
end

function Builder:busy()
	return #self.jobs > 0
end

-- Runs `callback` once nothing is left to build. Always deferred, so tabs
-- declared later in the same step are queued before it is decided.
function Builder:whenDone(callback)
	table.insert(self.waiting, callback)
	self:release()
end

function Builder:release()
	task.defer(function()
		if self:busy() or self.window.unloaded then
			return
		end
		local waiting = self.waiting
		self.waiting = {}
		for _, callback in waiting do
			task.spawn(callback)
		end
	end)
end

function Builder:finished(job)
	job.done = true
	local at = table.find(self.jobs, job)
	if at then
		table.remove(self.jobs, at)
	end
	if not self:busy() then
		self:release()
	end
end

function Builder:failed(job, message)
	self.window:recordError(job.tab.Title, message, job.trace)
	job.tab:Notice({ Title = Strings.get("This tab didn't finish loading"), Content = message, Kind = "danger" })
end

-- Runs a job until it ends, or, unless `rush`, until its time is up.
function Builder:step(job, rush)
	-- A Build that yielded on its own is resumed by whatever it waits for.
	if job.done or job.external or coroutine.status(job.thread) ~= "suspended" then
		return
	end
	local previous, previousRush = self.stepping, self.rushing
	self.stepping, self.rushing, self.started = job, rush == true, os.clock()
	local ok, marker = coroutine.resume(job.thread)
	self.stepping, self.rushing = previous, previousRush
	if not ok then
		self:failed(job, tostring(marker))
		self:finished(job)
	elseif not job.done and marker ~= PAUSE then
		job.external = true
	end
end

-- Called after each row: gives up the frame when the budget is spent.
function Builder:pace()
	local job = self.stepping
	if job and not self.rushing and coroutine.running() == job.thread and os.clock() - self.started >= self.budget then
		coroutine.yield(PAUSE)
	end
end

function Builder:nextJob()
	for _, job in self.jobs do
		if not job.external then
			return job
		end
	end
	return nil
end

function Builder:start()
	if self.running then
		return
	end
	self.running = true
	task.defer(function()
		while not self.window.unloaded do
			local job = self:nextJob()
			if not job then
				break
			end
			self:step(job)
			if not job.done or os.clock() - self.started >= self.budget then
				task.wait()
			end
		end
		self.running = false
	end)
end

function Builder:add(tab, build)
	local job = { tab = tab }
	job.thread = coroutine.create(function()
		local ok, message = xpcall(build, function(problem)
			job.trace = debug.traceback(tostring(problem), 2)
			return tostring(problem)
		end, tab)
		if not ok then
			self:failed(job, message)
		end
		self:finished(job)
	end)
	table.insert(self.jobs, job)
	if self.window.selected == tab then
		self:step(job, true)
	else
		self:start()
	end
end

-- The player opened a tab that is still waiting: build it now.
function Builder:open(tab)
	for _, job in self.jobs do
		if job.tab == tab then
			self:step(job, true)
			return
		end
	end
end

-- For anything that needs every saved row to exist. Does nothing from inside a
-- Build, which would otherwise build the rest from within one.
function Builder:finish()
	if self.stepping then
		return
	end
	for _, job in table.clone(self.jobs) do
		self:step(job, true)
	end
end

function Builder:stop()
	self.jobs, self.waiting = {}, {}
end

return Builder
