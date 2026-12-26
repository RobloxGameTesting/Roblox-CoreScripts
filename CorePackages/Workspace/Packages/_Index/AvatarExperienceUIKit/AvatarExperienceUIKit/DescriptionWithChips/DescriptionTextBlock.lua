local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Text = Foundation.Text

local function DescriptionTextBlock(props)
	return React.createElement(Text, {
		Text = props.text,
		tag = "size-full-0 auto-y text-body-large text-wrap text-align-x-left content-default",
		LayoutOrder = props.LayoutOrder,
	})
end

return DescriptionTextBlock