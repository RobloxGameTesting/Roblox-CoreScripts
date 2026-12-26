local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local function useSizedStableContainer(automaticSize)
	local stableContent = React.useMemo(function()
		local stableContent = Instance.new("Frame")
		stableContent.Name = "StableContent"
		stableContent.BackgroundTransparency = 1
		stableContent.BorderSizePixel = 0
		stableContent.AutomaticSize = automaticSize
		if automaticSize == Enum.AutomaticSize.Y then
			stableContent.Size = UDim2.fromScale(1, 0)
		elseif automaticSize == Enum.AutomaticSize.None then
			stableContent.Size = UDim2.fromScale(1, 1)
		else
			stableContent.Size = UDim2.fromOffset(0, 0)
		end
		return stableContent
	end, { automaticSize })

	React.useEffect(function()
		return function()
			stableContent:Destroy()
		end
	end, { stableContent })

	local callback = React.useCallback(function(parent)
		stableContent.Parent = parent
	end, { stableContent })

	return stableContent, callback
end

local function StableFadeHost(props)
	local sizedStableContainer, ref = useSizedStableContainer(props.contentSize)

	return React.createElement(React.Fragment, nil, {
		Host = React.createElement(View, {
			AnchorPoint = props.AnchorPoint,
			Position = props.Position,
			Size = props.Size,
			ZIndex = props.ZIndex,
			padding = props.padding,
			tag = props.tag,
			backgroundStyle = props.backgroundStyle,
			LayoutOrder = props.LayoutOrder,
			testId = props.testId,

			GroupTransparency = if props.isFading then props.transparency else nil,
			ref = ref,
		}),
		Content = if props.children ~= nil then ReactRoblox.createPortal(props.children, sizedStableContainer) else nil,
	})
end

return StableFadeHost