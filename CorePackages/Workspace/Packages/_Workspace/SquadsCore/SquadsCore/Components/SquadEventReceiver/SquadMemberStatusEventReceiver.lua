local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent
local GuiService = game:GetService("GuiService")

local Cryo = require(parent.Cryo)
local getStandardSizeAvatarHeadShotRbxthumb = require(parent.UserLib).Utils.getStandardSizeAvatarHeadShotRbxthumb
local React = require(parent.React)
local RoduxSquads = require(parent.RoduxSquads)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useLocalization = require(parent.Localization).Hooks.useLocalization
local userProfileStore = require(parent.UserProfiles).Stores.UserProfileStore
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local useCurrentSquadSelector = RoduxSquads.Hooks.useCurrentSquadSelector

local function SquadMemberStatusEventReceiver()
	local currentSquadSelector = useCurrentSquadSelector()
	local localUserId = useLocalUserId()
	local ref = React.useRef(nil)

	local localization = useLocalization({
		friendJoinedYourPartyText = "Feature.Squads.Label.FriendJoinedYourParty",
		multiplePeopleJoinedYourPartyText = "Feature.Squads.Label.MultiplePeopleJoinedYourParty",
		twoFriendsJoinedYourPartyText = "Feature.Squads.Label.TwoFriendsJoinedYourParty",
	})

	local callback = React.useCallback(function(p)
		return p.Squad.UserBlocking.isBlockedByMe
	end, {})
	local result = useSelector(callback)

	React.useEffect(function()
		local members = if currentSquadSelector then currentSquadSelector.members else nil

		if ref.current and members then
			local set = Cryo.List.toSet(Cryo.List.map(ref.current, function(p)
				return tostring(p.userId)
			end))

			local userIds = {}
			for _, member in members do
				local userId = tostring(member.userId)

				if not set[userId] and userId ~= localUserId and not result[userId] then
					table.insert(userIds, userId)
				end
			end

			local len = #userIds
			if len > 0 then
				if len > 2 then
					GuiService:SendNotification({
						Title = localization.multiplePeopleJoinedYourPartyText,
						Icon = getStandardSizeAvatarHeadShotRbxthumb(userIds[1]),
					})
				else
					userProfileStore.get().fetchNamesByUserIds(userIds, function(p)
						if #p.data > 0 and p.status == "success" then
							local title
							if len == 1 then
								title = localization.friendJoinedYourPartyText:gsub("{(.-)}", {
									combinedName = p.data[1].names.getCombinedName(false),
								})
							else
								title = localization.twoFriendsJoinedYourPartyText:gsub("{(.-)}", {
									combinedName1 = p.data[1].names.getCombinedName(false),
									combinedName2 = p.data[2].names.getCombinedName(false),
								})
							end
							local standardSizeAvatarHeadShotRbxthumb
							if len == 1 then
								standardSizeAvatarHeadShotRbxthumb = getStandardSizeAvatarHeadShotRbxthumb(userIds[1])
							else
								standardSizeAvatarHeadShotRbxthumb = getStandardSizeAvatarHeadShotRbxthumb(userIds[1])
							end

							GuiService:SendNotification({
								Title = title,
								Icon = standardSizeAvatarHeadShotRbxthumb,
							})
						end
					end)
				end
			end
		end

		ref.current = members
	end, { currentSquadSelector and currentSquadSelector.members })

	return nil
end

return SquadMemberStatusEventReceiver