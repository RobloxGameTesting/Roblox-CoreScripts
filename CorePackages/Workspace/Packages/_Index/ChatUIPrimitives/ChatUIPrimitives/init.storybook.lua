local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")

local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Foundation = require(parent.Foundation)

local FoundationProvider = Foundation.FoundationProvider
local useStyleSheet = Foundation.Hooks.useStyleSheet

local function StyleLinkPortal(props)
	local styleSheet = useStyleSheet()
	return ReactRoblox.createPortal(
		React.createElement("StyleLink", { StyleSheet = styleSheet }),
		props.overlay
	)
end

return {
	name = ChatUIPrimitives.Name,
	roact = React,
	reactRoblox = ReactRoblox,
	storyRoots = { ChatUIPrimitives },
	mapStory = function(props)
		return function(props2)
			local ref = React.useRef(Instance.new("Frame"))
			local focus = props2 and props2.focus
			if focus ~= nil and ref.current.Parent ~= focus then
				ref.current.Parent = focus
			end

			React.useLayoutEffect(function()
				ref.current.Size = UDim2.fromScale(1, 1)
				ref.current.BackgroundTransparency = 1
			end, {})

			return React.createElement(FoundationProvider, {
				colorMode = props2 and props2.theme,
				device = props2 and props2.platform,
				overlayGui = if focus ~= nil then ref.current else nil,
			}, {
				Child = React.createElement(props, props2),
				StyleLink =
					if focus ~= nil then React.createElement(StyleLinkPortal, { overlay = ref.current }) else nil,
			})
		end
	end,
}