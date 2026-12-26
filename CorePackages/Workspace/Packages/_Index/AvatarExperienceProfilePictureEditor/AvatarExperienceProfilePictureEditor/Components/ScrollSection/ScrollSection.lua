local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local Divider = Foundation.Divider
local ScrollView = Foundation.ScrollView
local Visibility = Foundation.Enums.Visibility

local scroll = {
	ScrollingDirection = Enum.ScrollingDirection.Y,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.fromScale(0, 0),
	scrollBarVisibility = Visibility.Auto,
}

local function renderScrollView(props)
	return React.createElement(ScrollView, {
		tag = "grow size-full-0",
		LayoutOrder = props.scrollLayoutOrder,
		scroll = scroll,
		selection = { Selectable = false },
		onAbsoluteCanvasSizeChanged = props.onAbsoluteCanvasSizeChanged,
		onAbsoluteWindowSizeChanged = props.onAbsoluteWindowSizeChanged,
	}, {
		Content = React.createElement(
			View,
			{ tag = "col size-full-0 auto-y padding-bottom-xlarge" },
			props.contentChildren
		),
	})
end

local function hasVerticalScrollOverflow(scrollingFrame): boolean -- 1 equivalent call inferred from this helper
	return scrollingFrame.AbsoluteCanvasSize.Y > scrollingFrame.AbsoluteWindowSize.Y + 1
end

local function ScrollSection(props)
	local pinHeader = props.pinHeader
	local useInternalScroll = props.useInternalScroll
	local children = props.children

	local state, setState = React.useState(false)

	local callback = React.useCallback(function(scrollingFrame)
		setState(hasVerticalScrollOverflow(scrollingFrame)) -- inferred equivalent call
	end, {})

	local onAbsoluteCanvasSizeChanged = React.useCallback(function(p)
		callback(p)
	end, { callback })

	local onAbsoluteWindowSizeChanged = React.useCallback(function(p)
		callback(p)
	end, { callback })

	local element
	if state then
		element = React.createElement(Divider, {
			Size = UDim2.new(1, 0, 0, 1),
			LayoutOrder = 2,
		})
	end

	local header
	if props.header then
		header = React.createElement(
			View,
			{ tag = "auto-xy", LayoutOrder = 1 },
			props.header
		)
	end

	local v = {
		onAbsoluteCanvasSizeChanged = onAbsoluteCanvasSizeChanged,
		onAbsoluteWindowSizeChanged = onAbsoluteWindowSizeChanged,
	}

	local v2 = pinHeader and header ~= nil

	local v3
	if not useInternalScroll then
		v3 = {
			StaticContent = React.createElement(
				View,
				{
					tag = "col size-full-0 auto-y padding-bottom-xlarge",
					LayoutOrder = if v2 then 2 else 1,
				},
				{
					Header = if not v2 and header then header else nil,
					Body = if children then React.createElement(React.Fragment, nil, children) else nil,
				}
			),
		}
	elseif v2 then
		v3 = {
			Header = header,
			ScrollContent = renderScrollView({
				contentChildren = children or {},
				scrollLayoutOrder = 2,
				onAbsoluteCanvasSizeChanged = v.onAbsoluteCanvasSizeChanged,
				onAbsoluteWindowSizeChanged = v.onAbsoluteWindowSizeChanged,
			}),
		}
	else
		v3 = {
			ScrollContent = renderScrollView({
				contentChildren = {
					Header = header,
					Body = if children then React.createElement(React.Fragment, nil, children) else nil,
				},
				scrollLayoutOrder = 1,
				onAbsoluteCanvasSizeChanged = v.onAbsoluteCanvasSizeChanged,
				onAbsoluteWindowSizeChanged = v.onAbsoluteWindowSizeChanged,
			}),
		}
	end

	local children2
	if not useInternalScroll and v2 then
		children2 = {
			Header = header,
			StaticContent = v3.StaticContent,
		}
	else
		children2 = v3
	end

	return React.createElement(View, {
		tag = {
			["col size-full-0 padding-top-xlarge"] = true,
			grow = useInternalScroll,
			["auto-y"] = not useInternalScroll,
		},
		LayoutOrder = props.layoutOrder,
	}, {
		Inner = React.createElement(View, {
			tag = {
				["col gap-small size-full-0"] = true,
				grow = useInternalScroll,
				["auto-y"] = not useInternalScroll,
			},
			LayoutOrder = 1,
		}, children2),
		ScrollAffordanceDivider = if useInternalScroll then element else nil,
	})
end

return ScrollSection