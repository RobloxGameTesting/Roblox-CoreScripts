local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local Types = require(ShareSheet.Types)

local signal = Signals.createSignal(nil)

local function useRecipientSearch(p, kind: string)
	local pageList = React.useMemo(function()
		return if kind ~= "" and p.search ~= nil then p.search(kind) else nil
	end, { p, kind })
	local signalState = SignalsReact.useSignalState(if pageList then pageList.getResult else signal)

	React.useEffect(function()
		if pageList then
			pageList.refresh()
		end
	end, { pageList })

	return {
		filterQuery = pageList and "" or kind,
		pageList = pageList or p,
		result = if pageList then signalState else nil,
	}
end

return useRecipientSearch