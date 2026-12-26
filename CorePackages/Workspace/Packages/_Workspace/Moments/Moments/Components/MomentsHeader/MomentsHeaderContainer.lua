local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local ImmersiveHeaderChrome = require(script.Parent.ImmersiveHeaderChrome)
local MomentsHeaderView = require(script.Parent.MomentsHeaderView)
local useMomentsHeaderViewModel = require(script.Parent.useMomentsHeaderViewModel)

local function MomentsHeaderContainer(props)
	local animateWithImmersiveChrome = props.animateWithImmersiveChrome == true
	local showHamburger = props.showHamburger ~= false
	local momentsHeaderViewModel = useMomentsHeaderViewModel(props, animateWithImmersiveChrome, showHamburger)

	local children = React.createElement(MomentsHeaderView, momentsHeaderViewModel)

	if animateWithImmersiveChrome then
		return React.createElement(ImmersiveHeaderChrome, {
			layoutOrder = props.layoutOrder,
			children = children,
		})
	end

	return children
end

return MomentsHeaderContainer