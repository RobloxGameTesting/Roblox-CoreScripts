local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local SetUIBloxToast = require(parent.NotificationModalsManager).SetUIBloxToast
local LinkingProtocol = require(parent.LinkingProtocol)
local SharedFlags = require(parent.SharedFlags)
local Constants = require(parent.DictationCore.Constants)
local useDictationInputBar = require(parent.DictationCore.useDictationInputBar)
local useInExperienceLocalization = require(ChatUIPrimitives.Hooks.useInExperienceLocalization)
local isLocalUserUnder13 = require(script.Parent.isLocalUserUnder13)
local U13PolicyToastStorage = require(parent.ExpChatShared.U13PolicyToastStorage)

local default = LinkingProtocol.LinkingProtocol.default
local SettingsRoute = LinkingProtocol.Enums.SettingsRoute
local DictationErrorReason = Constants.DictationErrorReason
local FFlagEnableRetryForLinkingProtocolFetch = SharedFlags.FFlagEnableRetryForLinkingProtocolFetch
local FIntLinkingProtocolFetchRetries = SharedFlags.FIntLinkingProtocolFetchRetries
local FIntLinkingProtocolFetchTimeoutMS = SharedFlags.FIntLinkingProtocolFetchTimeoutMS

local linkingResumeOnDataModelThread = SharedFlags.FFlagExpChatDictationMicToastFix
	and game:GetEngineFeature("LinkingResumeOnDataModelThread")

local function openMicSettings()
	default:switchToSettingsApp(SettingsRoute.Microphone)
end

local function supportsMicSettingsLink(p)
	if FFlagEnableRetryForLinkingProtocolFetch then
		local v = false
		local v2
		for _ = 0, FIntLinkingProtocolFetchRetries do
			local thread = task.spawn(function()
				v, v2 = default:supportsSwitchToSettingsApp(SettingsRoute.Microphone):await()
			end)
			p.current = thread
			task.wait(FIntLinkingProtocolFetchTimeoutMS / 1000)
			if coroutine.status(thread) ~= "dead" then
				task.cancel(thread)
			end
			if v2 ~= nil then
				break
			end
		end
		return v and v2 == true
	end
	local success, result = default:supportsSwitchToSettingsApp(SettingsRoute.Microphone):await()
	return success and result == true
end

local sequenceNumber = 0

local function useDictationNotices(flag: boolean)
	local ref = React.useRef(false)
	React.useEffect(function()
		if not flag or not linkingResumeOnDataModelThread then
			return nil
		end
		local v = { current = nil }
		local thread = task.spawn(function()
			local success, result = pcall(supportsMicSettingsLink, v)
			ref.current = success and result
		end)
		return function()
			ref.current = false
			task.cancel(thread)

			local current = v.current
			if current then
				pcall(task.cancel, current)
			end
		end
	end, { flag })

	local inExperienceLocalization = useInExperienceLocalization()
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(false)

	local onSessionStarted = React.useCallback(function()
		if ref2.current then
			return
		end
		ref2.current = true
		if not isLocalUserUnder13() or U13PolicyToastStorage.hasBeenShown() then
			return
		end
		U13PolicyToastStorage.markShown()
		SetUIBloxToast({
			toastTitle = inExperienceLocalization("CoreScripts.TextChat.ChatWindow.TranscriptionU13MicAccessToastHeader"),
			toastSubtitle = inExperienceLocalization("CoreScripts.TextChat.ChatWindow.TranscriptionU13MicAccessToastBody"),

			onActivated = function() end,
		})
	end, { inExperienceLocalization })

	local onPermissionResolved = React.useCallback(function(kind, _)
		if kind ~= "granted" or ref3.current or not isLocalUserUnder13() then
			return
		end
		ref3.current = true

		ref2.current = true
		SetUIBloxToast({
			toastTitle = inExperienceLocalization("CoreScripts.TextChat.ChatWindow.TranscriptionU13MicAccessToastHeader"),
			toastSubtitle = inExperienceLocalization("CoreScripts.TextChat.ChatWindow.TranscriptionU13MicAccessToastBody"),
		})
	end, { inExperienceLocalization })

	local onError = React.useCallback(function(_, p, _: string?)
		sequenceNumber += 1
		if p == DictationErrorReason.PermissionDenied then
			local current = ref.current
			SetUIBloxToast({
				toastTitle = inExperienceLocalization("CoreScripts.TextChat.ChatWindow.TranscriptionNoMicAccessToastHeader"),
				toastSubtitle = inExperienceLocalization(
					current and "CoreScripts.TextChat.ChatWindow.TranscriptionNoMicAccessToastBody"
						or "CoreScripts.TextChat.ChatWindow.TranscriptionNoMicAccessToastBodyAlternate"
				),
				sequenceNumber = sequenceNumber,
				onActivated = if current then openMicSettings else nil,
			})
			return
		end
		SetUIBloxToast({
			toastTitle = inExperienceLocalization(
				p == DictationErrorReason.LanguageUnsupported
					and "CoreScripts.TextChat.ChatWindow.TranscriptionLanguageUnsupported"
					or "CoreScripts.TextChat.ChatWindow.TranscriptionFailed"
			),

			sequenceNumber = sequenceNumber,
		})
	end, { inExperienceLocalization })

	return {
		onSessionStarted = onSessionStarted,
		onPermissionResolved = onPermissionResolved,
		onError = onError,
	}
end

return useDictationNotices