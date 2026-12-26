local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local ViewRecycler = require(parent.ViewRecycler)

local ConversationRowLookup = require(script.Parent.Parent.ConversationRowLookup)

local function useMarkedRowRef(callback, p)
	local recyclingAssignment = ViewRecycler.useRecyclingAssignment()
	local result = React.useMemo(function()
		local signal, setRow = Signals.createSignal(nil)
		return {
			getRow = signal,
			setRow = setRow,
			getIsMarking = Signals.createComputed(function(p)
				return callback(p).presentationSignal(p).markRows == true
			end),
		}
	end, { callback })
	local signalState = SignalsReact.useSignalState(result.getIsMarking)

	local callback2 = React.useCallback(function(p2)
		if p ~= nil then
			p.current = p2
		end
		result.setRow(p2)
	end, { p, result })

	React.useEffect(function()
		if not signalState then
			return nil
		end
		local lastRow
		local effect = Signals.createEffect(function(p)
			local id = callback(p).id
			local row = result.getRow(p)
			local flag = recyclingAssignment(p) ~= nil
			if lastRow ~= nil and lastRow ~= row then
				ConversationRowLookup.mark(lastRow, nil)
			end
			lastRow = row
			if row ~= nil then
				ConversationRowLookup.mark(row, if flag then id else nil)
			end
		end)
		return function()
			effect()
			if lastRow ~= nil then
				ConversationRowLookup.mark(lastRow, nil)
			end
		end
	end, { callback, result, recyclingAssignment, signalState })

	return if signalState then callback2 else nil
end

return useMarkedRowRef