local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local React = require(parent3.React)
local ReactUtils = require(parent3.ReactUtils)

local mockStyleComponent = require(parent2.Utility.mockStyleComponent)
local ReactTestingLibrary = require(parent3.Dev.ReactTestingLibrary)
local render = ReactTestingLibrary.render

local JestBenchmark = require(parent3.Dev.JestBenchmark)
local benchmark = JestBenchmark.benchmark

function measureFPS(p, value: number?)
	task.wait()
	task.wait()
	p.start("fps")
	task.wait(value or 0.5)
	p.stop()
end

function mountComponentTimes(p, count: number, p2: string)
	local list = {}
	for i = 1, count do
		list[i] = p
	end
	local result = mockStyleComponent(list)

	benchmark(`Mount {p2} {count} times`, function()
		local result2 = render(result)
		result2:unmount()
	end)
end

function AutoScrollingFrame(props)
	local clock = ReactUtils.useClock()

	return React.createElement("ScrollingFrame", {
		Size = UDim2.fromOffset(100, 100),
		CanvasSize = UDim2.fromOffset(100, 0),
		CanvasPosition = clock:map(function(value: number)
			return Vector2.new(0, value * 10000)
		end),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, props.children)
end

function scrollComponentTimes(child, count: number, p: string)
	local children = {}
	for i = 1, count do
		children[i] = child
	end

	children[count + 1] = React.createElement("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		FillDirection = Enum.FillDirection.Vertical,
	})

	local result = mockStyleComponent(React.createElement(AutoScrollingFrame, {}, children))

	benchmark(`Scroll {p} {count} times`, function(p)
		local result2 = render(result)
		measureFPS(p)
		result2:unmount()
	end)
end

return {
	mountComponentTimes = mountComponentTimes,
	scrollComponentTimes = scrollComponentTimes,
	measureFPS = measureFPS,
}