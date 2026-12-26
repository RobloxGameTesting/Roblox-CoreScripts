local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local ListRecipientsStatus = require(script.Parent.ListRecipientsStatus)
local RecipientLists = require(script.Parent.RecipientLists)
local Types = require(ShareSheet.Types)
local RecipientSource = require(script.Parent.RecipientSource)

local signal = Signals.createSignal({
	recipients = {},
	status = ListRecipientsStatus.Ready,
	nextPageToken = nil,
	isFetchingNextPage = false,
})

local v = {
	getResult = signal,
	refresh = function() end,
	loadMore = function(_: string) end,
}

local function useRecipientList(key, flag: boolean)
	local result = React.useMemo(function()
		return if flag then RecipientLists[key]() else v
	end, { key, flag })
	local signalState = SignalsReact.useSignalState(result.getResult)

	React.useEffect(function()
		result.refresh()
	end, { result })

	return signalState, result
end

return useRecipientList