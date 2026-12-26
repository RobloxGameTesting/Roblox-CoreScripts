local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local GameGetGameInfoStore = require(parent.DataHydration.GameGetGameInfoStore)

local DataStatus = require(parent.DataHydration).DataStatus

local FFlagAppChatMomentShareCardLoadingSkeletons = require(AppChat.Flags.FFlagAppChatMomentShareCardLoadingSkeletons)

local computed = Signals.createComputed(function()
	return nil
end)

local function useExperienceName(p: number?, flag: boolean)
	local text = if p and p ~= 0 then tostring(p) else nil

	local fetchGameInfo = if flag and text then GameGetGameInfoStore(false).getAndFetchGameInfo(text) else nil

	local signalState = SignalsReact.useSignalState(if fetchGameInfo then fetchGameInfo.data else computed)
	local signalState2
	if FFlagAppChatMomentShareCardLoadingSkeletons then
		signalState2 = SignalsReact.useSignalState(if fetchGameInfo then fetchGameInfo.status else computed)
	end

	return {
		name = if signalState then signalState.name else nil,
		isLoading = signalState2 == DataStatus.NotReady,
	}
end

return useExperienceName