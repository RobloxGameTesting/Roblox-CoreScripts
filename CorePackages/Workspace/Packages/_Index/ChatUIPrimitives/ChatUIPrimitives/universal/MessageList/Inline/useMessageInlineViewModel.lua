local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Types = require(script.Parent.Parent.Parent.Types)
local groupMessages = require(script.Parent.Parent.groupMessages)
local useMessageRowContents = require(script.Parent.Parent.useMessageRowContents)

local function hasIdentity(err) -- 2 equivalent calls inferred from this helper
	return err.message.author ~= nil and err.groupPosition.isFirst
end

local function renderKeyOf(err): string -- 1 equivalent call inferred from this helper
	local deliveryState = if err.message.deliveryState ~= nil then err.message.deliveryState else ""
	return `{hasIdentity(err)}|{deliveryState}` -- inferred equivalent call
end

local function useMessageInlineViewModel(callback)
	local messageRowContents = useMessageRowContents(callback)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return renderKeyOf(callback(p)) -- inferred equivalent call
		end)
	end, { callback })
	local signalState = SignalsReact.useSignalState(computed)

	local result = React.useMemo(function()
		local result = callback(false)
		return {
			hasIdentity = hasIdentity(result), -- inferred equivalent call
			deliveryState = result.message.deliveryState,
		}
	end, { callback, signalState })

	return {
		hasIdentity = result.hasIdentity,
		getMessageId = messageRowContents.getMessageId,
		getIdentity = messageRowContents.getIdentity,
		contents = messageRowContents.contents,
		deliveryState = result.deliveryState,
		replyText = messageRowContents.replyText,
	}
end

return useMessageInlineViewModel