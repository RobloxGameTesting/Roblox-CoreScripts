local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local Foundation = require(parent.Foundation)
local Enums = require(UserList.Common.Enums)
local Types = require(UserList.Common.Types)

local FFlagUserListCanonicalCtaAnalytics = require(UserList.Flags.FFlagUserListCanonicalCtaAnalytics)
local FFlagUserListActionsV2 = require(parent.SharedFlags).FFlagUserListActionsV2
local FFlagUserListHideNotJoinableJoin = require(parent.SharedFlags).FFlagUserListHideNotJoinableJoin

local IconName = Foundation.Enums.IconName
local ButtonVariant = Foundation.Enums.ButtonVariant
local ButtonTypes = Enums.ButtonTypes
local Joinability = Enums.Joinability

local dict = {
	AddFriend = { buttonType = ButtonTypes.Add, handlerKey = ButtonTypes.Add },
	AcceptFriendRequest = {
		buttonType = ButtonTypes.Accept,
		handlerKey = ButtonTypes.Accept,
		supportsDismiss = true,
	},
	PendingFriendRequest = { buttonType = ButtonTypes.Pending, isDisabled = true },
	CannotAddFriend = { buttonType = ButtonTypes.Add, isDisabled = true },
	Chat = {
		buttonType = ButtonTypes.Chat,
		handlerKey = ButtonTypes.Chat,
		variant = ButtonVariant.Standard,
	},
	JoinExperience = { buttonType = ButtonTypes.Join },
}

local function fn() end

local function isSupported(supportedActions, kind: string): boolean -- 1 equivalent call inferred from this helper
	if not supportedActions then
		return true
	end
	for _, supportedAction in supportedActions do
		if supportedAction == kind then
			return true
		end
	end
	return false
end

local function isJoinable(button, data): boolean -- 1 equivalent call inferred from this helper
	if not data or not data.enableJoinabilityCheck or button.type ~= ButtonTypes.JoinExperience then
		return true
	end
	return button.joinability ~= Joinability.NotJoinable
end

local function mapServerActionsToRowCta(player, dict2, p: string, data, p2: number?)
	if not player or not player.buttons then
		return { primaryCta = nil, secondaryCta = nil }
	end

	local supportedActions = if data then data.supportedActions else nil

	for _, button in player.buttons do
		local entry = dict[button.type]
		if
			(not FFlagUserListHideNotJoinableJoin or isJoinable(button, data)) -- inferred equivalent call
			and entry
			and isSupported(supportedActions, button.type) -- inferred equivalent call
		then
			local fn2 = if entry.handlerKey then dict2[entry.handlerKey] else nil
			local primaryCta = {
				type = entry.buttonType,
				onActivated = if fn2
					then function()
						fn2(p, if FFlagUserListCanonicalCtaAnalytics then p2 else nil)
					end
					else fn,

				isDisabled = if FFlagUserListActionsV2
					then (if entry.isDisabled or button.disabledReason ~= nil then true else nil)
					else entry.isDisabled,
				disabledReason = button.disabledReason,
				variant = entry.variant,
				minWidth = if data then data.primaryCtaMinWidth else nil,
				maxWidth = if data then data.primaryCtaMaxWidth else nil,
			}

			local secondaryCta
			if entry.supportsDismiss and data and data.showDismissForRequests then
				local fn3 = dict2[ButtonTypes.Dismiss]
				secondaryCta = {
					type = ButtonTypes.Dismiss,
					icon = IconName.X,
					onActivated = if fn3
						then function()
							fn3(p, if FFlagUserListCanonicalCtaAnalytics then p2 else nil)
						end
						else fn,
				}
			end

			return { primaryCta = primaryCta, secondaryCta = secondaryCta }
		end
	end

	return { primaryCta = nil, secondaryCta = nil }
end

return mapServerActionsToRowCta