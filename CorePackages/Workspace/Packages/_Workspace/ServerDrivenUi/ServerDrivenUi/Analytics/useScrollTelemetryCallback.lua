local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local UnifiedLogging = require(parent.UnifiedLogging)
local Display = require(parent.Display)
local GetDisplayStore = Display.GetDisplayStore

local feedScroll = require(parent.ScrollTelemetry).feedScroll

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors

local function useScrollTelemetryCallback(p, p2, p3)
	local callback = React.useCallback(
		function(distance: number, scrollDuration: number, startPos: number)
			if p and p.current ~= nil and p2.current then
				local current = p2.current
				local scrollingDirection = p.current.ScrollingDirection
				local scrollAreaSize = 0
				if scrollingDirection == Enum.ScrollingDirection.X then
					scrollAreaSize = p.current.AbsoluteSize.X
				elseif scrollingDirection == Enum.ScrollingDirection.Y then
					scrollAreaSize = p.current.AbsoluteSize.Y
				else
					p3.dependencies.logger.reportError(SduiErrors.SduiErrorType.InvalidScrollDirection, {
						name = `{current.collectionId}`,
						message = `Direction {scrollingDirection.Name} is an unsupported option for feedScroll event`,
					}, p3.appPage)
				end

				local viewportSize = GetDisplayStore(false).getViewportSize(false)

				local v = {
					distance = distance,
					screenSizeX = viewportSize.X,
					screenSizeY = viewportSize.Y,
					scrollAreaSize = scrollAreaSize,
					scrollDepth = if scrollAreaSize > 0 then distance / scrollAreaSize else nil,
					startDepth = if scrollAreaSize > 0 then startPos / scrollAreaSize else nil,
					startPos = startPos,
					scrollDuration = scrollDuration,
					sortPos = current.collectionPosition,
					gameSetTypeId = tostring(current.collectionId),
					gameSetTargetId = nil,
				}
				feedScroll(p3.dependencies.eventIngest, p3.appPage, scrollingDirection, v)
			end
		end,
		{
			p3,
			p2,
			p,
		}
	)
	return callback
end

return useScrollTelemetryCallback