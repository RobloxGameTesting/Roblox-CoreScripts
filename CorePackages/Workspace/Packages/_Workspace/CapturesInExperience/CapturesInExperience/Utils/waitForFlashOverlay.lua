local parent = script.Parent.Parent

local Constants = require(parent.Constants)

local function waitForFlashOverlay(object)
	local state = object:getState()
	if not state[Constants.RoduxKey].IsOverlayFlashActive then
		return
	end

	local startTime = tick()
	while
		object:getState()[Constants.RoduxKey].IsOverlayFlashActive
		and not (tick() - startTime > Constants.FlashTimeout)
	do
		task.wait()
	end
end

return waitForFlashOverlay