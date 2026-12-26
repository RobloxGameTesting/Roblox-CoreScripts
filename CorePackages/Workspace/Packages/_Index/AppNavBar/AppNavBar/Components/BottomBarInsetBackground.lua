local Package = script.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local VisibilityControl = require(Package.VisibilityControl)
local getScrollAwayEnabled = require(Package.getScrollAwayEnabled)

local useTokens = Foundation.Hooks.useTokens

local function BottomBarInsetBackground(props)
	local tokens = useTokens()
	local color3 = tokens.Color.Common.NavigationBar.Color3
	local transparency = tokens.Color.Common.NavigationBar.Transparency
	local surface0Color3 = tokens.Color.Surface.Surface_0.Color3
	local surface0Transparency = tokens.Color.Surface.Surface_0.Transparency

	local backgroundColor, setBackgroundColor = React.useBinding(color3)
	local backgroundTransparency, setBackgroundTransparency = React.useBinding(transparency)

	React.useEffect(function()
		local function update(x: number) -- 2 equivalent calls inferred from this helper
			local alpha = 1 - x
			setBackgroundColor(color3:Lerp(surface0Color3, alpha))
			setBackgroundTransparency(transparency + (surface0Transparency - transparency) * alpha)
		end

		if not getScrollAwayEnabled() then
			update(if props.isVisible then 1 else 0) -- inferred equivalent call
			return nil
		end

		local footerBinding = VisibilityControl.getFooterBinding()
		local result = React.__subscribeToBinding(footerBinding, update)
		update(footerBinding:getValue()) -- inferred equivalent call
		return result
	end, { props.isVisible, color3, transparency, surface0Color3, surface0Transparency })

	return React.createElement("Frame", {
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		Size = props.Size,
		BorderSizePixel = 0,
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = backgroundTransparency,
		Active = true,
		ZIndex = 0,
	})
end

return React.memo(BottomBarInsetBackground)