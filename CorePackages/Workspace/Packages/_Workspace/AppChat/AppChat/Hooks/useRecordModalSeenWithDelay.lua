local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local LuauPolyfill = require(parent.LuauPolyfill)
local clearTimeout = LuauPolyfill.clearTimeout
local setTimeout = LuauPolyfill.setTimeout
local StatusCodes = require(parent.Http).StatusCodes
local Logger = require(AppChat.Logger)

local useRecordModalSequenceResponseForConversation = require(AppChat.Hooks.useRecordModalSequenceResponseForConversation)

local function useRecordModalSeenWithDelay(data)
	local dispatch = useDispatch()
	local state, setState = React.useState(false)

	local recordModalSequenceResponseForConversation = useRecordModalSequenceResponseForConversation(data.conversationId)
	React.useEffect(
		function()
			setState(false)
		end,
		{
			data.modalSequence,
			data.modalId,
			data.conversationId,
			data.modalVariant,
		}
	)

	local modalId = data.canRecordAction
		and not state
		and data.actionToRecord
		and data.modalSequence
		and (data.modalId or data.modalVariant)
	local callback = React.useCallback(
		function()
			local actionToRecord = data.actionToRecord
			local v
			if data.conversationId then
				v = recordModalSequenceResponseForConversation(
					actionToRecord,
					data.modalSequence,
					data.modalId,
					data.modalVariant
				)
			else
				v = dispatch(
					AppChatNetworking.rodux.RecordModalSequenceResponse.API(
						actionToRecord,
						data.modalSequence,
						data.modalId
					)
				)
			end

			v:andThen(function(p)
				if p and p.responseCode == StatusCodes.OK then
					setState(true)
				end
			end)
				:catch(function(err)
					Logger:warning(
						`Error in {data.modalSequence} {data.modalId} -> RecordModalSequenceResponse seen: {tostring(err)}`
					)
				end)
		end,
		{
			dispatch,
			data.actionToRecord,
			data.modalId,
			data.modalSequence,
			data.conversationId,
			recordModalSequenceResponseForConversation,
		}
	)

	React.useEffect(function()
		local result
		if modalId then
			if data.delayMs and data.delayMs > 0 then
				result = setTimeout(callback, data.delayMs)
			else
				callback()
			end
		end
		return function()
			if result then
				clearTimeout(result)
			end
		end
	end, { data.delayMs, callback, modalId })
end
return useRecordModalSeenWithDelay