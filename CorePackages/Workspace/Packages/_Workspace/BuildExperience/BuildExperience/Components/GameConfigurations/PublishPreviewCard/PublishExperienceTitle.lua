local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local VerifiedBadge = require(parent.VerifiedBadges.VerifiedBadge)

local chatTypes = require(BuildExperience.Chat.chatTypes)

local Image = Foundation.Image
local Text = Foundation.Text
local View = Foundation.View

local function getGameIconUrl(target) -- 1 equivalent call inferred from this helper
	return target.gameIcon or `rbxthumb://type=GameIcon&id={target.universeId}&w=150&h=150`
end

local function PublishExperienceTitle(props)
	local testId = props.testId or "publish-experience-title"
	local target = props.target
	local creatorName = target.creatorName or ""

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "row align-y-center gap-medium size-full-0 auto-y",
		testId = testId,
	}, {
		GameIcon = React.createElement(Image, {
			LayoutOrder = 1,
			Image = getGameIconUrl(target), -- inferred equivalent call
			ScaleType = Enum.ScaleType.Crop,
			tag = "size-1200-1200 radius-medium clip bg-surface-200",
			testId = `{testId}-game-icon`,
		}),
		Details = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "col fill size-full-0 auto-y" },
			{
				Title = React.createElement(Text, {
					LayoutOrder = 1,
					Text = target.experienceName,
					tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
				}),
				CreatorRow = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "row align-y-center gap-xsmall size-full-0 auto-y" },
					{
						CreatorName = React.createElement(Text, {
							LayoutOrder = 1,
							Text = creatorName,
							tag = "shrink auto-xy text-body-medium text-wrap text-align-x-left content-default",
						}),
						VerifiedBadge = if props.isCreatorVerified == true
							then React.createElement(VerifiedBadge, {
								LayoutOrder = 2,
								testId = `{testId}-verified-badge`,
							})
							else nil,
					}
				),
			}
		),
	})
end

return PublishExperienceTitle