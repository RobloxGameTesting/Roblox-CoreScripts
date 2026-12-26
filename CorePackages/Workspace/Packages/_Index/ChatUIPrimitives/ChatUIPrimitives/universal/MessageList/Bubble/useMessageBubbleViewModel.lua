local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Types = require(script.Parent.Parent.Parent.Types)
local groupMessages = require(script.Parent.Parent.groupMessages)
local isObservingAuthor = require(script.Parent.Parent.isObservingAuthor)
local ObservingUserContext = require(script.Parent.Parent.ObservingUserContext)
local useMessageRowContents = require(script.Parent.Parent.useMessageRowContents)
local getBubbleCornerRadii = require(script.Parent.getBubbleCornerRadii)
local Sizing = require(script.Parent.Parent.Parent.Sizing)
local Types2 = require(script.Parent.Types)

local function renderKeyOf(err): string -- 1 equivalent call inferred from this helper
	local author = err.message.author
	local userId = if author ~= nil then author.userId else ""
	local deliveryState = if err.message.deliveryState ~= nil then err.message.deliveryState else ""
	return `{err.groupPosition.isFirst}|{err.groupPosition.isLast}|{userId}|{deliveryState}`
end

local function useMessageBubbleViewModel(callback)
	local observingUserId = ObservingUserContext.useObservingUserId()
	local cornerRadius = Sizing.useSizing().bubble.cornerRadius
	local messageRowContents = useMessageRowContents(callback)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return renderKeyOf(callback(p)) -- inferred equivalent call
		end)
	end, { callback })
	local signalState = SignalsReact.useSignalState(computed)
	local hasReplyLabel = messageRowContents.replyLabel ~= nil

	local result = React.useMemo(function()
		local result = callback(false)
		local observingAuthor = isObservingAuthor(result.message.author, observingUserId)
		local hasAuthor = result.message.author ~= nil
		local alignment = observingAuthor and "right" or "left"
		return {
			alignment = alignment,
			groupPosition = result.groupPosition,
			isObservingUser = observingAuthor,
			showUsername = result.groupPosition.isFirst and hasAuthor and not observingAuthor and not hasReplyLabel,
			showAvatar = not observingAuthor and result.groupPosition.isLast and hasAuthor,
			cornerRadii = getBubbleCornerRadii(result.groupPosition, alignment, cornerRadius),
			deliveryState = result.message.deliveryState,
		}
	end, { callback, signalState, observingUserId, cornerRadius, hasReplyLabel })

	return {
		alignment = result.alignment,
		groupPosition = result.groupPosition,
		isObservingUser = result.isObservingUser,
		showUsername = result.showUsername,
		showAvatar = result.showAvatar,
		cornerRadii = result.cornerRadii,
		getMessageId = messageRowContents.getMessageId,
		getIdentity = messageRowContents.getIdentity,
		contents = messageRowContents.contents,
		deliveryState = result.deliveryState,
		replyText = messageRowContents.replyText,
		replyLabel = messageRowContents.replyLabel,
	}
end

return useMessageBubbleViewModel