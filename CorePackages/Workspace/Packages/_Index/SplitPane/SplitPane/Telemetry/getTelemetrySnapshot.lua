local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent
local Display = require(parent.Display)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local SplitPaneTelemetry = require(script.Parent.SplitPaneTelemetry)

local function getTelemetrySnapshot(p, p2)
	local displayStore = Display.GetDisplayStore(p2)
	local viewportSize = displayStore.getViewportSize(p2)
	local platformScale = displayStore.getPlatformScale(p2)
	local designSpaceViewportWidth = displayStore.getDesignSpaceViewportWidth(p2)
	local currentScreenOrientation = p.getCurrentScreenOrientation(p2)
	local isLandscapeLeft = currentScreenOrientation == Enum.ScreenOrientation.LandscapeLeft
		or currentScreenOrientation == Enum.ScreenOrientation.LandscapeRight
	local vector2
	if viewportSize ~= Vector2.new(1, 1) and currentScreenOrientation ~= nil then
		vector2 = Vector2.new(math.round(designSpaceViewportWidth), math.round(viewportSize.Y / platformScale))
	end
	return {
		viewportSize = vector2,
		isLandscape = isLandscapeLeft,
		view = if p.getIsSplitPaneCollapsedOrNotActive(p2)
			then SplitPaneTelemetry.View.Hidden
			else SplitPaneTelemetry.View.Shown,
		userId = LocalUserIdStore.getCurrentUserId(p2),
	}
end

return getTelemetrySnapshot