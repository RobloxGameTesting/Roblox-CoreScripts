local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Types = require(script.Parent.Parent.Parent.Types)
local groupMessages = require(script.Parent.Parent.groupMessages)
local useMessageRowContents = require(script.Parent.Parent.useMessageRowContents)

local function renderKeyOf(err): string -- 1 equivalent call inferred from this helper
	local author = err.message.author
	local userId = if author ~= nil then author.userId else ""
	return `{err.groupPosition.isFirst}|{userId}`
end

local function useMessageDiscussionViewModel(callback)
	local messageRowContents = useMessageRowContents(callback)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return renderKeyOf(callback(p)) -- inferred equivalent call
		end)
	end, { callback })
	local signalState = SignalsReact.useSignalState(computed)

	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			return callback(p).message.sentAtUnixMilliseconds
		end)
	end, { callback })

	local result = React.useMemo(function()
		local result = callback(false)
		return {
			showIdentity = result.groupPosition.isFirst and result.message.author ~= nil,
		}
	end, { callback, signalState })

	return {
		showIdentity = result.showIdentity,
		getMessageId = messageRowContents.getMessageId,
		getIdentity = messageRowContents.getIdentity,
		getSentAtUnixMilliseconds = computed2,
		contents = messageRowContents.contents,
	}
end

return useMessageDiscussionViewModel