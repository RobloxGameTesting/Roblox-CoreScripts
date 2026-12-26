local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local UserLib = require(parent.UserLib)
local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions
local Constants = UserLib.Utils.Constants
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local FFlagAddCommunityDeactivatedToJoinPrompt = require(parent.SharedFlags).FFlagAddCommunityDeactivatedToJoinPrompt

local useContext = React.useContext
local useEventConnection = ReactUtils.useEventConnection
local Enums = require(parent.ProfilePlatform.Enums)

local fetchGroupDetails = require(Groups.Common.fetchGroupDetails)
local postJoinGroup = require(Groups.Common.postJoinGroup)
local fetchGroupActions = require(Groups.Common.fetchGroupActions)

local ServiceOverrideContext = require(Groups.Components.CoreUI.ServiceOverrideContext)

local Types = require(Groups.Common.Types)
local constants = require(Groups.Common.constants)
local THUMBNAIL_SIZE = constants.THUMBNAIL_SIZE

local function parseMembershipStatusFromActions(actions)
	local buttons = actions.buttons or {}

	local kind
	local disabledReason
	if #buttons > 0 then
		kind = buttons[1].type
		disabledReason = buttons[1].disabledReason
	end

	local isViewCommunity = kind == Enums.ProfileActions.ViewCommunity or kind == Enums.ProfileActions.ViewFullProfile

	local hasPendingRequest = kind == Enums.ProfileActions.CancelJoinCommunityRequest

	local isJoinCommunity = kind == Enums.ProfileActions.JoinCommunity or kind == Enums.ProfileActions.Follow

	return {
		isAlreadyMember = isViewCommunity and not disabledReason,
		hasPendingRequest = hasPendingRequest,
		isEligible = isJoinCommunity and not disabledReason,
		disabledReason = disabledReason,
	}
end

local function buildGroupJoinPromptData(player)
	if not player then
		return nil
	end

	local components = player.components or {}
	local communityProfileHeader = components.CommunityProfileHeader or {}
	local actions = components.Actions or {}

	local membershipStatusFromActions = parseMembershipStatusFromActions(actions)

	return {
		groupName = communityProfileHeader.name,
		isGroupVerified = communityProfileHeader.isVerified,
		ownerName = communityProfileHeader.ownerName,
		ownerIsVerified = communityProfileHeader.ownerIsVerified,
		ownerUserId = communityProfileHeader.ownerUserId,
		membersCount = if communityProfileHeader.counts then communityProfileHeader.counts.membersCount else nil,
		isAlreadyMember = membershipStatusFromActions.isAlreadyMember,
		hasPendingRequest = membershipStatusFromActions.hasPendingRequest,
		isEligible = membershipStatusFromActions.isEligible,
		disabledReason = membershipStatusFromActions.disabledReason,
		hasSocialModules = communityProfileHeader.hasSocialModules,
	}
end

local function PromptConnections(player)
	local roactService = useRoactService(RoactNetworking)

	local serviceOverride = useContext(ServiceOverrideContext)
	local groupService = serviceOverride.groupService
	local guiService = serviceOverride.guiService

	local localization = useLocalization({
		notificationJoined = "Feature.Groups.Notification.Joined",
		notificationFollowing = "Feature.Groups.Notification.Following",
		notificationJoinRequestPending = "Feature.Groups.Notification.JoinRequestPending",
		notificationFailedToLoad = "Feature.Groups.Notification.FailedToLoad",
		notificationFailedToJoin = "Feature.Groups.Notification.FailedToJoin",
		notificationFailedToFollow = "Feature.Groups.Notification.FailedToFollow",
		notificationGroupDoesNotExist = "Feature.Groups.Notification.GroupDoesNotExist",
		notificationGroupModerated = "Feature.Groups.Notification.GroupModerated",

		notificationGroupDeactivated = FFlagAddCommunityDeactivatedToJoinPrompt
			and "Feature.Groups.Notification.GroupDeactivated"
			or nil,
	})

	local ref = React.useRef(nil)

	local function closePrompt() -- 3 equivalent calls inferred from this helper
		ref.current = nil
		player.closePrompt()
	end

	local callback = React.useCallback(function(p: number, p2: string, title: string?)
		groupService:PromptJoinCompleted(
			p,
			false,
			Enum.GroupMembershipStatus.None,
			p2
		)
		guiService:SendNotification({
			Title = title, Icon = "rbxasset://textures/ui/ErrorIcon.png",
		})
		closePrompt() -- inferred equivalent call
	end, { groupService, guiService, player.closePrompt })

	local callback2 = React.useCallback(
		function(p: number, flag: boolean, p2: string, flag2: boolean?)
			local v
			if flag2 then
				v = localization.notificationFailedToLoad
			elseif flag then
				v = localization.notificationFailedToJoin
			else
				v = localization.notificationFailedToFollow
			end

			callback(p, p2, v)
		end,
		{ callback }
	)

	local callback3 = React.useCallback(function(p: number, p2)
		return function()
			local v = not p2 or p2.hasSocialModules == nil or p2.hasSocialModules

			local groupName = p2 and p2.groupName or ""

			postJoinGroup(roactService, p):andThen(function()
				return fetchGroupActions(roactService, p):andThen(function(p3)
					if p3.errors then
						callback2(
							p,
							v,
							"Network error on join prompt: Some group components failed to load",
							false
						)
						return
					end
					local components = p3.components or {}
					local actions = components.Actions or {}
					local membershipStatusFromActions = parseMembershipStatusFromActions(actions)
					local v2, text

					if membershipStatusFromActions.isAlreadyMember then
						v2 = Enum.GroupMembershipStatus.Joined
						if v then
							text = localization.notificationJoined
						else
							text = localization.notificationFollowing
						end
					elseif membershipStatusFromActions.hasPendingRequest then
						v2 = Enum.GroupMembershipStatus.JoinRequestPending
						text = localization.notificationJoinRequestPending
					else
						callback2(
							p,
							v,
							"Unexpected membership status after join prompt",
							false
						)
						return
					end

					groupService:PromptJoinCompleted(p, true, v2, "")
					closePrompt() -- inferred equivalent call

					local title = string.gsub(text, "{groupName}", groupName)
					local rbxthumb = getRbxthumbWithTypeSizeAndOptions(
						tostring(p),
						Constants.RbxthumbTypes.GroupIcon,
						THUMBNAIL_SIZE
					)

					guiService:SendNotification({
						Title = title,
						Icon = rbxthumb,
					})
				end, function(err)
					callback2(
						p,
						v,
						"Network error on join prompt: " .. err.StatusMessage,
						false
					)
				end)
			end, function(err)
				callback2(
					p,
					v,
					"Network error on join prompt: " .. err.StatusMessage,
					false
				)
			end)
		end
	end, { roactService, callback2, localization, groupService, guiService, player.closePrompt })

	local callback4 = React.useCallback(function(p: number, p2)
		return function()
			local v = if p2 and p2.isAlreadyMember then true else false
			local v2 = if p2 and p2.hasPendingRequest then true else false

			local v3
			if v then
				v3 = Enum.GroupMembershipStatus.AlreadyMember
			elseif v2 then
				v3 = Enum.GroupMembershipStatus.JoinRequestPending
			else
				v3 = Enum.GroupMembershipStatus.None
			end

			groupService:PromptJoinCompleted(p, true, v3, "")
			closePrompt() -- inferred equivalent call
		end
	end, { groupService, player.closePrompt })

	local callback5 = React.useCallback(
		function(p: number)
			local current = {}
			ref.current = current

			local v = {
				onJoin = callback3(p, nil),
				onClose = callback4(p, nil),
			}

			player.openGroupJoinPrompt(p, nil, v)

			fetchGroupDetails(roactService, p):andThen(function(p2)
				if ref.current ~= current then
					return
				end

				local components = p2.components or {}
				local hasKey = next(components) ~= nil
				local hasCommunityLocked = components.CommunityLocked ~= nil
				local hasErrors = p2.errors ~= nil

				local hasCommunityDeactivated = FFlagAddCommunityDeactivatedToJoinPrompt
					and components.CommunityDeactivated ~= nil

				local communityProfileHeader = components.CommunityProfileHeader or {}
				local v = communityProfileHeader.hasSocialModules == nil or communityProfileHeader.hasSocialModules

				if hasErrors then
					if ref.current ~= current then
						return
					end
					callback2(
						p,
						v,
						"Network error on join prompt: Some group components failed to load",
						true
					)
				elseif not hasKey then
					if ref.current ~= current then
						return
					end
					callback(p, "Group does not exist", localization.notificationGroupDoesNotExist)
				elseif hasCommunityDeactivated then
					if ref.current ~= current then
						return
					end
					callback(p, "Group is deactivated", localization.notificationGroupDeactivated)
				elseif hasCommunityLocked then
					if ref.current ~= current then
						return
					end
					callback(p, "Group is currently moderated", localization.notificationGroupModerated)
				else
					if ref.current ~= current then
						return
					end

					local groupJoinPromptData = buildGroupJoinPromptData(p2)

					local v2 = {
						onJoin = callback3(p, groupJoinPromptData),
						onClose = callback4(p, groupJoinPromptData),
					}
					player.openGroupJoinPrompt(p, groupJoinPromptData, v2)
				end
			end, function(err)
				if ref.current ~= current then
					return
				end
				callback(
					p,
					"Network error on join prompt: " .. err.StatusMessage,
					localization.notificationFailedToLoad
				)
			end)
		end,
		{
			player.openGroupJoinPrompt,
			roactService,
			localization,
			callback3,
			callback4,
			callback,
			callback2,
		}
	)

	useEventConnection(groupService.ShowJoinPrompt, callback5)

	return React.createElement(React.Fragment, {}, {})
end

return PromptConnections