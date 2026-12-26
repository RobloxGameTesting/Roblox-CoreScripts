local CorePackages = game:GetService("CorePackages")
local Packages = CorePackages.Packages
local Signals = require(Packages.Signals)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagExpChatWindowSyncUnibar = SharedFlags.FFlagExpChatWindowSyncUnibar
local FFlagEnableAEGIS2CommsFAEUpsell = SharedFlags.FFlagEnableAEGIS2CommsFAEUpsell

local defineFastFlag = game:DefineFastFlag("ExpChatOnShowIconChatAvailabilityStatus", false)
local getChatStatusStore
if defineFastFlag then
	local ExpChat = require(CorePackages.Workspace.Packages.ExpChat)
	getChatStatusStore = ExpChat.Stores.GetChatStatusStore
end

local UniversalAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy)

local function new(chatStatusStore)
	local signal, setCoreGuiEnabled = Signals.createSignal(true)
	local signal2, setLocalUserChat = Signals.createSignal(false)
	local signal3, setChatActiveCalledByDeveloper = Signals.createSignal(false)
	local signal4, setVisibleViaChatSelector = Signals.createSignal(false)
	local signal5, setGameSettingsChatVisible
	if FFlagExpChatWindowSyncUnibar then
		signal5, setGameSettingsChatVisible = Signals.createSignal(false)
	end

	local isRegionLocked = UniversalAppPolicy.getAppFeaturePolicies().getExperienceChatAvailability() == "regionLocked"
	local v = FFlagEnableAEGIS2CommsFAEUpsell and defineFastFlag
	local computed = Signals.createComputed(function(p): boolean
		if not signal(p) then
			return false
		elseif not v and signal2(p) then
			return true
		end

		if not FFlagExpChatWindowSyncUnibar and signal4(p) then
			return true
		end
		if not FFlagExpChatWindowSyncUnibar and signal3(p) then
			return true
		elseif FFlagExpChatWindowSyncUnibar and signal5(p) then
			return true
		end

		if v and chatStatusStore.getChatStatus(p) ~= "NoOne" then
			return true
		end

		return isRegionLocked
	end)

	local computed2
	if FFlagExpChatWindowSyncUnibar then
		computed2 = Signals.createComputed(function(p): boolean
			if computed(p) and signal5(p) then
				return true
			end

			return false
		end)
	end

	return {
		getIsChatIconVisible = computed,
		getIsChatWindowVisible = computed2,
		setCoreGuiEnabled = setCoreGuiEnabled,
		setLocalUserChat = setLocalUserChat,
		setChatActiveCalledByDeveloper = setChatActiveCalledByDeveloper,
		setVisibleViaChatSelector = setVisibleViaChatSelector,
		setGameSettingsChatVisible = setGameSettingsChatVisible,
	}
end

return {
	new = new,
	default = new(if defineFastFlag then getChatStatusStore(false) else nil),
}