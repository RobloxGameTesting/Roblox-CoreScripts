local InExperienceDetailsPrompt = script:FindFirstAncestor("InExperienceDetailsPrompt")
local parent = InExperienceDetailsPrompt.Parent
local React = require(parent.React)
local DataHydration = require(parent.DataHydration)
local VerifiedBadges = require(parent.VerifiedBadges)

local Foundation = require(parent.Foundation)
local Text = Foundation.Text

local function InExperienceDetailsPromptSubtitle(props)
	if props.creator.hasVerifiedBadge then
		return React.createElement(VerifiedBadges.EmojiWrapper, {
			emoji = VerifiedBadges.emoji.verified,
			layoutOrder = props.layoutOrder,
		}, {
			CreatorName = React.createElement(Text, {
				Text = props.creator.name,
				tag = "text-body-large content-default auto-xy text-truncate-split padding-right-xxsmall",
			}),
		})
	end

	return React.createElement(Text, {
		Text = props.creator.name,
		tag = "text-body-large content-default auto-xy text-truncate-split padding-right-xxsmall",
		LayoutOrder = props.layoutOrder,
	})
end

return InExperienceDetailsPromptSubtitle