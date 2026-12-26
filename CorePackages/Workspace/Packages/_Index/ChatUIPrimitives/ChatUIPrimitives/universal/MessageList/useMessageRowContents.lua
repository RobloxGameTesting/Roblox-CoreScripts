local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local FFlagExpChatIdentityDisplayColor = require(ChatUIPrimitives.Flags.FFlagExpChatIdentityDisplayColor)
local FFlagExpChatMessageListTranslationAndRephrase = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListTranslationAndRephrase)
local FFlagExpChatTextChannelWindowPlayerRoles = require(parent.SharedFlags).FFlagExpChatTextChannelWindowPlayerRoles
local Types = require(script.Parent.Parent.Types)
local getReplyPreview = require(script.Parent.Reply.getReplyPreview)
local groupMessages = require(script.Parent.groupMessages)
local unpackContent = require(script.Parent.Parent.ContentKinds.unpackContent)

local function contentKindsKey(err): string
	local list = {}
	for _, content in err.message.contents do
		local result = unpackContent(content)
		if result ~= nil then
			table.insert(list, result)
		end
	end
	return table.concat(list, ",")
end

local function useMessageRowContents(callback)
	local computed
	if FFlagExpChatMessageListTranslationAndRephrase then
		computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				return callback(p).message.id
			end)
		end, { callback })
	end

	local getIdentity = React.useMemo(function()
		return function(p)
			local author = callback(p).message.author
			if author == nil then
				return nil
			end
			return {
				userId = author.userId,
				displayName = author.displayName,
				displayColor = if FFlagExpChatIdentityDisplayColor then author.displayColor else nil,
				roles = if FFlagExpChatTextChannelWindowPlayerRoles then author.roles else nil,
				isRobloxVerified = false,
				avatarContent = `rbxthumb://type=AvatarHeadShot&id={author.userId}&w=150&h=150`,
			}
		end
	end, { callback })

	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			return contentKindsKey(callback(p))
		end)
	end, { callback })
	local kindsKey = SignalsReact.useSignalState(computed2)

	local contents = React.useMemo(function()
		local result = callback(false)
		local result2 = {}
		for k, content in result.message.contents do
			local kind = unpackContent(content)
			if kind == nil then
				continue
			end

			table.insert(result2, {
				kind = kind,
				getContent = function(p)
					local content2 = callback(p).message.contents[k]
					local result = unpackContent(content2)
					if result == kind then
						return content2
					end
					return content
				end,
			})
		end

		return result2
	end, { callback, kindsKey })

	local computed3 = React.useMemo(function()
		return Signals.createComputed(function(p)
			return getReplyPreview.getReplyText(callback(p).message)
		end)
	end, { callback })
	local computed4 = React.useMemo(function()
		return Signals.createComputed(function(p)
			return getReplyPreview.getReplyLabel(callback(p).message)
		end)
	end, { callback })

	local replyText = SignalsReact.useSignalState(computed3)
	local replyLabel = SignalsReact.useSignalState(computed4)

	return {
		getMessageId = computed,
		getIdentity = getIdentity,
		contents = contents,
		kindsKey = kindsKey,
		replyText = replyText,
		replyLabel = replyLabel,
	}
end

return useMessageRowContents