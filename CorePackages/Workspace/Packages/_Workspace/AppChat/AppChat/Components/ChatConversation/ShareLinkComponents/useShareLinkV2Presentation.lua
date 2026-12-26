local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local DataHydration = require(parent.DataHydration)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local GetShareLinkV2Store = require(AppChat.Stores.GetShareLinkV2Store)
local ShareLinkV2Presentation = require(script.Parent.ShareLinkV2Presentation)
local getShareLinkV2Presentation = require(script.Parent.getShareLinkV2Presentation)

local signal = Signals.createSignal(nil)
local signal2 = Signals.createSignal(DataHydration.DataStatus.NotReady)

local function useShareLinkV2Presentation(value: string?)
	local shareLinkV2Store = GetShareLinkV2Store(false)
	local fetchClassification = React.useMemo(function()
		return if value then shareLinkV2Store.getAndFetchClassification(value) else nil
	end, { shareLinkV2Store, value or "" })
	local signalState = useSignalState(if fetchClassification then fetchClassification.data else signal)
	local signalState2 = useSignalState(if fetchClassification then fetchClassification.status else signal2)

	if fetchClassification == nil then
		return nil
	end
	return getShareLinkV2Presentation(signalState, signalState2)
end

return useShareLinkV2Presentation