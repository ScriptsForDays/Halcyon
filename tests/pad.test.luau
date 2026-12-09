-- Pad: two numbers picked together by moving a dot in a box.

local window = Halcyon:CreateWindow({ Title = "Pad", Folder = "PadHub", SavePreferences = false })
local section = window:Tab({ Title = "Aim" }):Section({ Title = "Offset" })
local seen
local pad = section:Pad({
	Title = "Aim offset",
	Min = -10,
	Max = 10,
	Step = 0.5,
	Suffix = " px",
	Flag = "AimOffset",
	Callback = function(value)
		seen = value
	end,
})
Stub.flush()
local box = Stub.byName(pad.Frame, "Pad")
local field, dot = Stub.byName(box, "Field"), Stub.byName(box, "Dot")

Stub.equal(pad:Get(), Vector2.new(0, 0), "it starts in the middle of the range")
Stub.equal(dot.Position, UDim2.fromScale(0.5, 0.5), "with the dot in the middle of the box")
Stub.equal(seen, nil, "making it does not run the Callback")
Stub.equal(Stub.byName(pad.Frame, "Value").Text, "0.0 px, 0.0 px", "the readout shows both numbers with the suffix")

pad:Set(Vector2.new(5, 10))
Stub.flush()
Stub.equal(seen, Vector2.new(5, 10), "Set runs the Callback with a Vector2")
Stub.equal(dot.Position, UDim2.fromScale(0.75, 0), "right is the larger x and up is the larger y")
pad:Set(Vector2.new(3.3, -99))
Stub.equal(pad:Get(), Vector2.new(3.5, -10), "values snap to the step and stay inside the range")

-- A drag: the press glides there, each move after it is exact.
Stub.place(field, 100, 100, 200, 100)
Stub.manualFrames = true
local moves = 0
Stub.drag(box, Vector2.new(150, 150), { Vector2.new(300, 100), Vector2.new(100, 200) }, function(point)
	moves += 1
	Stub.equal(dot.Position, UDim2.fromScale((point.X - 100) / 200, (point.Y - 100) / 100), "while dragged the dot is under the pointer")
end)
Stub.manualFrames = false
Stub.flush()
Stub.equal(moves, 2, "the drag moved twice")
Stub.equal(pad:Get(), Vector2.new(-10, -10), "the drag ends on the corner under the pointer")
Stub.equal(seen, Vector2.new(-10, -10), "and the Callback has the last value")

-- Saved and restored through a config.
pad:Set(Vector2.new(2, 4))
local values = window:GetValues()
pad:Set(Vector2.new(0, 0))
window:SetValues(values)
Stub.equal(pad:Get(), Vector2.new(2, 4), "a saved pair comes back")

-- Live = false waits for the drag to end. Separate ranges per axis.
local calls = 0
local wide = section:Pad({
	Title = "Map spot",
	Min = Vector2.new(0, 0),
	Max = Vector2.new(100, 50),
	Default = Vector2.new(25, 50),
	Live = false,
	Callback = function()
		calls += 1
	end,
})
Stub.flush()
local wideBox = Stub.byName(wide.Frame, "Pad")
Stub.equal(Stub.byName(wideBox, "Dot").Position, UDim2.fromScale(0.25, 0), "a Default is shown where it belongs")
Stub.place(Stub.byName(wideBox, "Field"), 0, 0, 100, 50)
Stub.drag(wideBox, Vector2.new(10, 10), { Vector2.new(50, 25), Vector2.new(100, 50) })
Stub.equal(calls, 1, "Live = false runs the Callback once, when the drag ends")
Stub.equal(wide:Get(), Vector2.new(100, 0), "each axis keeps its own range")
window:Unload()
