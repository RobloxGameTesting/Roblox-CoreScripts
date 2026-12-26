local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local FFlagMomentsRenderAvatarPostsInFeed = require(parent.SharedFlags).FFlagMomentsRenderAvatarPostsInFeed

local Badge = Foundation.Badge
local Chip = Foundation.Chip
local View = Foundation.View

local BadgeShape = Foundation.Enums.BadgeShape
local BadgeSize = Foundation.Enums.BadgeSize
local BadgeVariant = Foundation.Enums.BadgeVariant
local ChipSize = Foundation.Enums.ChipSize
local ChipVariant = Foundation.Enums.ChipVariant

local useLocalization = Localization.Hooks.useLocalization

local MomentContext = require(script.Parent.Parent.Parent.MomentContext)

local v = { partnerContent = "Feature.Moments.Label.RobloxPartnerContent" }

local function noop() end

local function StatusChip(props)
	local localization = useLocalization(v)
	local moment = MomentContext.useMoment()
	local data = moment.store.getData(false)

	if data.kind == "ad" then
		return React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			tag = "row align-x-left auto-xy",
		}, {
			Chip = React.createElement(Chip, {
				text = "Ad",
				size = ChipSize.Small,
				variant = ChipVariant.Standard,

				trailing = {
					iconName = BuilderIcons.Icon.CircleI,
					onActivated = noop,
				},
				onActivated = noop,
			}),
		})
	end

	if data.kind == "experience" and data.isOfficialContent then
		return nil
	end

	local isSponsored
	if FFlagMomentsRenderAvatarPostsInFeed then
		isSponsored = data.kind == "experience" and data.isSponsored
	else
		isSponsored = data.isSponsored == true
	end
	if isSponsored then
		local partnerContent = localization.partnerContent
		local text = if partnerContent ~= nil and partnerContent ~= "" then partnerContent else "Roblox Partner Content"
		return React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			tag = "row align-x-left auto-xy",
		}, {
			Badge = React.createElement(Badge, {
				text = text,
				variant = BadgeVariant.Neutral,
				size = BadgeSize.Small,
				shape = BadgeShape.Box,
			}),
		})
	end

	return nil
end

return React.memo(StatusChip)