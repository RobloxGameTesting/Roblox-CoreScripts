local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local useAbbreviatedNumberLocalization = Localization.Hooks.useAbbreviatedNumberLocalization
local VerifiedBadges = require(parent.VerifiedBadges)
local UserLib = require(parent.UserLib)
local Constants = UserLib.Utils.Constants
local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions

local View = Foundation.View
local Text = Foundation.Text
local Image = Foundation.Image
local Chip = Foundation.Chip
local ChipSize = Foundation.Enums.ChipSize

local EmojiWrapper = VerifiedBadges.EmojiWrapper
local TextKeys = require(Groups.Common.TextKeys)
local Types = require(Groups.Common.Types)
local useMembersFollowersLabel = require(Groups.Hooks.useMembersFollowersLabel)
local useGroupsWrapperContext = require(Groups.Contexts.useGroupsWrapperContext)
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local function GroupListItem(props)
	local groupsWrapperContext = useGroupsWrapperContext()
	local group = props.group
	if not group then
		return nil
	end
	local memberCount = group.memberCount or 0

	local truncatedCount = useAbbreviatedNumberLocalization(if memberCount > 0 then memberCount else nil)

	local membersFollowersLabel = useMembersFollowersLabel({
		hasSocialModules = group.hasSocialModules or false,
		count = memberCount,
		truncatedCount = truncatedCount,
		capitalize = false,
	})

	local localization = useLocalization({ owned = TextKeys.LabelOwned })

	local id = group.id
	local image = React.useMemo(function()
		if group.thumbnail and group.thumbnail ~= "" then
			return group.thumbnail
		end
		return getRbxthumbWithTypeSizeAndOptions(
			tostring(id),
			Constants.RbxthumbTypes.GroupIcon,
			150
		)
	end, { id, group.thumbnail })

	local onActivated = React.useCallback(function()
		if id then
			groupsWrapperContext.navigateTo.groupDetails(id)
		end
	end, { groupsWrapperContext.navigateTo.groupDetails, id })

	local text = if FFlagLuaAppAddTestIdsForArrow then `--communities-list-{props.slot or "joined"}-item` else nil

	local text2 = if props.showMemberCount and group.memberCount ~= nil then membersFollowersLabel else nil

	local roleChip = React.useMemo(function()
		if not props.showRank then
			return nil
		end

		if group.isOwner then
			return React.createElement(Chip, {
				text = localization.owned,
				size = ChipSize.Small,
				LayoutOrder = 3,
				isChecked = true,
				onActivated = function() end,
			})
		end
		local name = if group.role and group.role.name and group.role.name ~= "" then group.role.name else nil
		if name then
			return React.createElement(Chip, {
				text = name,
				size = ChipSize.Small,
				LayoutOrder = 3,
				onActivated = function() end,
			})
		end

		return nil
	end, { props.showRank, group.isOwner, group.role, localization.owned })

	return React.createElement(View, {
		tag = "row size-full-0 auto-y gap-large align-y-center padding-small radius-medium",
		LayoutOrder = props.layoutOrder,
		onActivated = onActivated,
		testId = if text then `{text}-{id}` else nil,
	}, {
		Thumbnail = React.createElement(Image, {
			testId = if text then `{text}-thumbnail-{id}` else nil,
			LayoutOrder = 1,
			Image = image,
			Size = UDim2.fromOffset(38, 38),
			tag = "radius-medium bg-surface-100",
		}),
		Details = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "col size-full-0 auto-y fill" },
			{
				NameRow = React.createElement(
					View,
					{ tag = "row auto-y size-full-0 align-y-center", LayoutOrder = 1 },
					{
						Name = if group.groupHasVerifiedBadge
							then React.createElement(EmojiWrapper, {
								emoji = VerifiedBadges.emoji.verified,
								layoutOrder = 1,
							}, {
								NameText = React.createElement(Text, {
									Text = group.name or "",
									tag = "auto-xy text-align-x-left content-default text-title-medium text-no-wrap text-truncate-end padding-right-small",
								}),
							})
							else React.createElement(Text, {
								Text = group.name or "",
								tag = "auto-xy text-align-x-left content-default text-title-medium text-no-wrap text-truncate-end",
								LayoutOrder = 1,
							}),
					}
				),
				Meta = text2 and React.createElement(Text, {
					Text = text2,
					tag = "auto-xy text-align-x-left content-muted text-no-wrap text-truncate-end text-body-medium",
					LayoutOrder = 2,
				}) or nil,
			}
		),
		RoleChip = roleChip,
	})
end

return React.memo(GroupListItem)