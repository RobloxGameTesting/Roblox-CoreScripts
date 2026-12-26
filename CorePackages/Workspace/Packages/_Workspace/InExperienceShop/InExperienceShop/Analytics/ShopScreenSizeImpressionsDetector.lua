local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)

local getShopViewportBounds = require(script.Parent.getShopViewportBounds)
local getShopImpressionsViewportBounds = getShopViewportBounds.getShopImpressionsViewportBounds
local ShopImpressionsDetector = require(script.Parent.ShopImpressionsDetector)

local vector2 = Vector2.new(1920, 1080)

local function ShopScreenSizeImpressionsDetector(props)
	local currentCamera = workspace.CurrentCamera
	local v = if currentCamera then currentCamera.ViewportSize else vector2
	local state, setState = React.useState(v)

	React.useEffect(function()
		local currentCamera = workspace.CurrentCamera
		if currentCamera == nil then
			return function() end
		end

		local viewportSizeChangedConnection = currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			setState(currentCamera.ViewportSize)
		end)

		return function()
			viewportSizeChangedConnection:Disconnect()
		end
	end, {})

	local getViewPortBounds = React.useCallback(function()
		local current = if props.parentRef then props.parentRef.current else nil
		return getShopImpressionsViewportBounds(state, current)
	end, { props.parentRef, state })

	return React.createElement(ShopImpressionsDetector, {
		parentRef = props.parentRef,
		onRequestImpressionsSignal = props.onRequestImpressionsSignal,
		getViewPortBounds = getViewPortBounds,
		pageFilter = props.pageFilter,
		collectObjectsFunc = props.collectObjectsFunc,
		filterImpressionFunc = props.filterImpressionFunc,
		onImpressionsDetected = props.onImpressionsDetected,
		scanDebounceSeconds = props.scanDebounceSeconds,
	})
end

return ShopScreenSizeImpressionsDetector