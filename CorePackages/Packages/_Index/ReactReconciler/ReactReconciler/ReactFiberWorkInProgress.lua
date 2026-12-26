-- 2 of 2 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local ReactFiberLane = require(script.Parent.ReactFiberLane)
local _workInProgressRootSkippedLanes = ReactFiberLane.NoLanes
local mergeLanes = ReactFiberLane.mergeLanes

local exports = {}

function exports.workInProgressRootSkippedLanes(value)
	if value == nil then
		return _workInProgressRootSkippedLanes
	end

	_workInProgressRootSkippedLanes = value
	return _workInProgressRootSkippedLanes
end

function exports.markSkippedUpdateLanes(p)
	_workInProgressRootSkippedLanes = mergeLanes(p, _workInProgressRootSkippedLanes)
end

return exports