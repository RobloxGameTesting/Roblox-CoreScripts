local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local React = require(parent.React)
local MessageBus = require(parent.MessageBus).MessageBus
local t = require(parent.t)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local PromptsHandler = require(script.Parent.PromptsHandler).PromptsHandler
local PromptsEntryPoint = require(script.Parent.PromptsEntryPoint)
local isPinShortcutAvailable = require(script.Parent.isPinShortcutAvailable)
local isCustomAppEntryPointAutoJoinAvailable = require(script.Parent.isCustomAppEntryPointAutoJoinAvailable)
local isRecentInstall = require(script.Parent.isRecentInstall)
local getOsInfo = require(script.Parent.getOsInfo)
local consumeCoplaySession = require(script.Parent.consumeCoplaySession)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies

local SharedFlags = require(parent.SharedFlags)

local FFlagEdpGameLeavePromptsPassPinShortcutAvailable = require(parent.SharedFlags).FFlagEdpGameLeavePromptsPassPinShortcutAvailable

local FFlagEdpGameLeavePromptsPassCustomAppEntryPointAutoJoin = require(parent.SharedFlags).FFlagEdpGameLeavePromptsPassCustomAppEntryPointAutoJoin
local FFlagAddPinExperienceTargetDestinationGUACPolicy = SharedFlags.FFlagAddPinExperienceTargetDestinationGUACPolicy

local defineFastFlag = game:DefineFastFlag("AvoidShowingMobileUpsellDialogOnDesktopHackyLuaFix", false)

local defineFastFlag2 = game:DefineFastFlag("PassInPinShortcutTargetDestinationToUpsellResolver", false)
local FFlagEdpGameLeavePromptsPassIsRecentInstall = SharedFlags.FFlagEdpGameLeavePromptsPassIsRecentInstall
local FFlagEdpGameLeavePromptsPassOsVersion = SharedFlags.FFlagEdpGameLeavePromptsPassOsVersion
local FFlagEdpGameLeavePromptsPassIsCoplaySession = SharedFlags.FFlagEdpGameLeavePromptsPassIsCoplaySession

local function EdpGameLeavePromptsHandler(props)
	local state, setState = React.useState({ count = 0 })
	local count = state.count
	local coplaySession = state.coplaySession
	local result = React.useMemo(isPinShortcutAvailable, {})
	local customAppEntryPointAutoJoinAvailable = React.useMemo(function()
		return FFlagEdpGameLeavePromptsPassCustomAppEntryPointAutoJoin and isCustomAppEntryPointAutoJoinAvailable()
	end, {})

	local v = if FFlagEdpGameLeavePromptsPassOsVersion then React.useMemo(getOsInfo, {}) else nil
	local localUserId = if FFlagEdpGameLeavePromptsPassIsRecentInstall then useLocalUserId() else nil

	local pinExperienceTargetDestination = if FFlagAddPinExperienceTargetDestinationGUACPolicy
		then getAppFeaturePolicies().getPinExperienceTargetDestination()
		else "HomeScreen"

	local clientAttributes = React.useMemo(
		function()
			if props.universeId == nil then
				return nil
			end
			local v2 = { universeId = props.universeId }
			if FFlagEdpGameLeavePromptsPassPinShortcutAvailable then
				if defineFastFlag and FFlagAddPinExperienceTargetDestinationGUACPolicy then
					if pinExperienceTargetDestination == "Desktop" then
						v2.isPinnedShortcutAvailableDesktop = tostring(result)

						v2.isPinnedShortcutAvailable = "false"
					else
						v2.isPinnedShortcutAvailable = tostring(result)
					end
				else
					v2.isPinnedShortcutAvailable = tostring(result)
				end
			end
			if FFlagEdpGameLeavePromptsPassCustomAppEntryPointAutoJoin then
				v2.isCustomAppEntryPointAutoJoinAvailable = tostring(customAppEntryPointAutoJoinAvailable)
			end
			if FFlagEdpGameLeavePromptsPassOsVersion and v ~= nil then
				v2.osName = v.osName
				v2.osMajorVersion = v.osMajorVersion
			end

			if FFlagEdpGameLeavePromptsPassIsRecentInstall and count > 0 then
				v2.isRecentInstall = tostring(isRecentInstall(localUserId))
			end

			if FFlagEdpGameLeavePromptsPassIsCoplaySession and count > 0 then
				v2.isCoplaySession = tostring(
					coplaySession ~= nil and coplaySession.universeId == v2.universeId and coplaySession.isCoplaySession
				)
			end

			if defineFastFlag2 and FFlagAddPinExperienceTargetDestinationGUACPolicy then
				v2.pinnedShortcutTargetDestination = getAppFeaturePolicies().getPinExperienceTargetDestination()
			end

			return v2
		end,
		{
			props.universeId,
			result,
			customAppEntryPointAutoJoinAvailable,
			pinExperienceTargetDestination,
			localUserId,
			count,
			coplaySession,
		}
	)

	React.useEffect(function()
		if props.universeId == nil then
			return
		end
		if not FFlagEdpGameLeavePromptsPassPinShortcutAvailable and not result then
			return
		end

		local subscriber = MessageBus.Subscriber.new()
		local messageId = MessageBus.getMessageId("Game", "onGameLeave")
		subscriber:subscribe({
			mid = messageId,
			validateParams = t.table,
		}, function()
			local universeId = props.universeId

			local coplaySession = if FFlagEdpGameLeavePromptsPassIsCoplaySession
				then { universeId = universeId, isCoplaySession = consumeCoplaySession(universeId) }
				else nil

			setState(function(p)
				return { count = p.count + 1, coplaySession = coplaySession }
			end)
		end)

		return function()
			subscriber:unsubscribeWithMsgId(messageId)
		end
	end, { result, props.universeId })

	if count == 0 or clientAttributes == nil then
		return nil
	end
	if not FFlagEdpGameLeavePromptsPassPinShortcutAvailable and not result then
		return nil
	end

	return React.createElement(PromptsHandler, {
		key = "EdpPrompts" .. tostring(count),
		entryPoint = PromptsEntryPoint.ExperienceDetailsPageSessionEnd,
		clientAttributes = clientAttributes,
	})
end

return EdpGameLeavePromptsHandler