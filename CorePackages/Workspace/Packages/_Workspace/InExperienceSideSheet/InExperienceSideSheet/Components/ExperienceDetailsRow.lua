local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local VerifiedBadge = require(parent.VerifiedBadges.VerifiedBadge)

local Image = Foundation.Image
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View
local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens

local UnibarList = require(InExperienceSideSheet.Components.UnibarList)

local useExperienceDetails = require(InExperienceSideSheet.Hooks.useExperienceDetails)
local useExperienceIcon = require(InExperienceSideSheet.Hooks.useExperienceIcon)

local function ExperienceDetailsRow(props)
	local tokens = useTokens()

	local text, v, v2 = useExperienceDetails()
	local image = useExperienceIcon()

	local v3 = tokens.Padding.XXSmall * 2
	local yOffset = tokens.Typography.TitleMedium.LineHeight * tokens.Typography.TitleMedium.FontSize - v3
	local yOffset2 = tokens.Typography.BodyMedium.LineHeight * tokens.Typography.BodyMedium.FontSize - v3

	local experienceNameSkeleton
	if not text and v2 then
		experienceNameSkeleton = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "size-full-0 auto-y padding-y-xxsmall" },
			{
				Skeleton = React.createElement(Skeleton, {
					Size = UDim2.new(1, 0, 0, yOffset),
					radius = Radius.Small,
					testId = "experience-name-placeholder",
				}),
			}
		)
	end

	local name = if v then v.name else nil
	local hasVerifiedBadge = if v then v.hasVerifiedBadge == true else false
	local creatorRow
	if name ~= nil and name ~= "" then
		creatorRow = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "row align-y-center gap-xsmall size-full-0 auto-y" },
			{
				CreatorName = React.createElement(Text, {
					LayoutOrder = 1,
					Text = name,
					tag = "shrink auto-xy text-body-medium text-align-x-left text-truncate-end content-default",
				}),
				VerifiedBadge = if hasVerifiedBadge
					then React.createElement(VerifiedBadge, {
						LayoutOrder = 2,
						testId = "experience-creator-verified-badge",
					})
					else nil,
			}
		)
	elseif v2 then
		creatorRow = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "size-full-0 auto-y padding-y-xxsmall" },
			{
				Skeleton = React.createElement(Skeleton, {
					Size = UDim2.new(1, 0, 0, yOffset2),
					radius = Radius.Small,
					testId = "experience-publisher-placeholder",
				}),
			}
		)
	end

	return React.createElement(View, {
		tag = "row align-y-center gap-small size-full-0 auto-y padding-y-large",
		LayoutOrder = props.layoutOrder,
	}, {
		Leading = React.createElement(
			View,
			{ tag = "row align-y-center fill gap-medium auto-y", LayoutOrder = 1 },
			{
				ExperienceIconContainer = React.createElement(
					View,
					{ tag = "size-1000", LayoutOrder = 1 },
					{
						ExperienceIcon = image and React.createElement(Image, {
							Image = image,
							tag = "size-full radius-small",
						}),
						ExperienceIconSkeleton = not image and React.createElement(Skeleton, {
							Size = UDim2.fromScale(1, 1),
							radius = Radius.Small,
						}),
					}
				),
				ExperienceNameContainer = React.createElement(
					View,
					{ tag = "col fill gap-none auto-y", LayoutOrder = 2 },
					{
						ExperienceName = text and React.createElement(Text, {
							LayoutOrder = 1,
							Text = text,
							tag = "size-full-0 auto-y text-title-medium text-align-x-left text-truncate-split content-emphasis",
						}),
						ExperienceNameSkeleton = experienceNameSkeleton,
						CreatorRow = creatorRow,
					}
				),
			}
		),
		UnibarList = React.createElement(UnibarList, { layoutOrder = 3 }),
	})
end

return React.memo(ExperienceDetailsRow)