local AppPageShell = script:FindFirstAncestor("AppPageShell")
local parent = AppPageShell.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local PageTypes = require(AppPageShell.PageTypes)

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function PageStickyHeader(props)
	local topPadding = props.topPadding
	local backgroundStyle = props.backgroundStyle
	local slots = props.slots
	local chromeHeight = props.chromeHeight or 0

	local tokens = useTokens()
	local state, setState = React.useBinding(0)

	local size = React.useMemo(function()
		return state:map(function(value: number)
			return UDim2.new(1, 0, 0, value + chromeHeight)
		end)
	end, { state, chromeHeight })

	local slots2 = React.useMemo(function()
		if slots == nil or next(slots) == nil then
			return nil
		end
		local slots2 = {}
		for k, slot in slots do
			slots2[`Sticky{k}`] = slot
		end
		return slots2
	end, { slots })

	local size2 = React.useMemo(function()
		return state:map(function(yOffset: number)
			return UDim2.new(1, 0, 0, yOffset)
		end)
	end, { state })

	local callback = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.Y)
	end, {})

	if slots2 == nil then
		return nil
	end

	return React.createElement(View, {
		Size = size2,
		LayoutOrder = 1,
		ZIndex = 2,
		ClipsDescendants = false,
	}, {
		Translation = React.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ClipsDescendants = false,
			[React.Change.AbsoluteSize] = callback,
		}, {
			Background = React.createElement("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				Size = size,
				BackgroundColor3 =
					if backgroundStyle then backgroundStyle.Color3 else tokens.Color.Surface.Surface_0.Color3,
				BackgroundTransparency =
					if backgroundStyle and backgroundStyle.Transparency ~= nil then backgroundStyle.Transparency else 0,
				BorderSizePixel = 0,
				ZIndex = 0,
			}),

			Content = React.createElement(View, {
				tag = `col size-full-0 auto-y {props.tag or ""}`,
			}, {
				TopSpacer = if topPadding and topPadding > 0
					then React.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, topPadding),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						LayoutOrder = 1,
					})
					else nil,

				Body = React.createElement(
					View,
					{ tag = "col size-full-0 auto-y", LayoutOrder = 2 },
					slots2
				),
			}),
		}),
	})
end

return React.memo(PageStickyHeader)