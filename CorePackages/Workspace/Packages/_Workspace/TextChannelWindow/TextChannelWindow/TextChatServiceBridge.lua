local TextChannelWindow = script:FindFirstAncestor("TextChannelWindow")
local parent = TextChannelWindow.Parent

local SharedFlags = require(parent.SharedFlags)
local Message = require(script.Parent.Message)
local TextChannelWindowAnalytics = require(script.Parent.TextChannelWindowAnalytics)
local textChannelWindowPerfTracker = require(parent.ChatUIPrimitives).Telemetry.TextChannelWindowPerfTracker
local TextChatServiceIntegration = require(script.Parent.TextChatServiceIntegration)
local createChannelMessagesStore = require(script.Parent.createChannelMessagesStore)
local isTextSourceMuted = require(script.Parent.isTextSourceMuted)
local connectHistoryReplay = require(script.Parent.connectHistoryReplay)

local FFlagExpChatTextChannelWindowHistoryReplay = require(script.Parent.Flags.FFlagExpChatTextChannelWindowHistoryReplay)

local FFlagExpChatTextChannelWindowChannelSystemMessages = require(script.Parent.Flags.FFlagExpChatTextChannelWindowChannelSystemMessages)

local getFFlagExpChatProtectedChatInternalAPIs = SharedFlags.getFFlagExpChatProtectedChatInternalAPIs
local getFFlagExpChatUseChatMuteStore = require(script.Parent.getFFlagExpChatUseChatMuteStore)

local function getMessageStatus(p): string
	local status = p.Status
	if status == Enum.TextChatMessageStatus.Success then
		return "success"
	elseif status == Enum.TextChatMessageStatus.TextFilterFailed then
		return "filter_failed"
	elseif status == Enum.TextChatMessageStatus.Floodchecked then
		return "floodchecked"
	elseif status == Enum.TextChatMessageStatus.InvalidPrivacySettings then
		return "invalid_privacy_settings"
	elseif status == Enum.TextChatMessageStatus.InvalidTextChannelPermissions then
		return "invalid_permissions"
	elseif status == Enum.TextChatMessageStatus.MessageTooLong then
		return "message_too_long"
	elseif status == Enum.TextChatMessageStatus.ModerationTimeout then
		return "moderation_timeout"
	end
	return "unknown"
end

local function createTextChatServiceBridge(service, name: string, data, p)
	local connectionsByTextChannel = {}

	local function connectChannel(textChannel)
		if connectionsByTextChannel[textChannel] then
			return
		end

		local isRBXSystem = textChannel.Name == "RBXSystem"
		local messageReceivedConnection = textChannel.MessageReceived:Connect(function(p)
			if not FFlagExpChatTextChannelWindowChannelSystemMessages and not p.TextSource and not isRBXSystem then
				return
			end

			if getFFlagExpChatUseChatMuteStore() and p.TextSource and isTextSourceMuted(p.TextSource) then
				return
			end
			local mapped = TextChatServiceIntegration.mapTextChatMessage(p, name)
			if mapped.content == "" then
				data.removeMessage(textChannel, mapped.messageId)
			else
				data.upsertMessage(textChannel, mapped)
			end

			if p.TextSource and tostring(p.TextSource.UserId) ~= name then
				textChannelWindowPerfTracker.startReceiveInterval(p.MessageId, textChannel.Name)
			end
			TextChannelWindowAnalytics.emit(TextChannelWindowAnalytics.Counters.MessageReceived, {
				status = getMessageStatus(p),
				target_text_channel_category = TextChannelWindowAnalytics.getChannelCategory(textChannel.Name),
			})
		end)
		local connections = { messageReceivedConnection }
		connectionsByTextChannel[textChannel] = connections
		table.insert(
			connections,
			textChannel.Destroying:Connect(function()
				for _, connection in connections do
					connection:Disconnect()
				end
				connectionsByTextChannel[textChannel] = nil
			end)
		)

		textChannel.ChildRemoved:Connect(function(textSource)
			if textSource:IsA("TextSource") and tostring(textSource.UserId) == name then
				data.clearChannel(textChannel)
			end
		end)
	end

	service.SendingMessage:Connect(function(data2)
		if not data2.TextSource then
			return
		end
		local v = if getFFlagExpChatProtectedChatInternalAPIs() then data2.TextInternal else data2.Text
		if v == "" then
			return
		end
		local textChannel = data2.TextChannel
		if not textChannel then
			return
		end

		textChannelWindowPerfTracker.startSendInterval(data2.MessageId, textChannel.Name)
		local mappedSendingMessage = TextChatServiceIntegration.mapSendingMessage(data2, name)
		data.insertIfAbsent(textChannel, mappedSendingMessage)
	end)

	for _, textChannel in service:GetDescendants() do
		if textChannel:IsA("TextChannel") then
			connectChannel(textChannel)
		end
	end

	service.DescendantAdded:Connect(function(textChannel)
		if textChannel:IsA("TextChannel") then
			connectChannel(textChannel)
		end
	end)
	service.DescendantRemoving:Connect(function(textChannel)
		if textChannel:IsA("TextChannel") then
			data.removeChannelEntry(textChannel)
		end
	end)

	if FFlagExpChatTextChannelWindowHistoryReplay then
		local function startHistoryReplay()
			connectHistoryReplay(function(items)
				local valuesByKey = {}
				for _, item in items do
					local textChannel = item.TextChannel
					local textSource = item.TextSource
					if
						not textChannel
						or not textSource
						or getFFlagExpChatUseChatMuteStore() and isTextSourceMuted(textSource)
					then
						continue
					end

					local mapped = TextChatServiceIntegration.mapTextChatMessage(item, name)
					if mapped.content == "" then
						continue
					end
					local list = valuesByKey[textChannel] or {}
					valuesByKey[textChannel] = list
					table.insert(list, Message.markHistorical(mapped))
				end
				for k, value in valuesByKey do
					data.insertHistorical(k, value)
				end
			end, { service = service, defer = if p then p.defer else nil })
		end

		if p and p.whenCanChat then
			p.whenCanChat(startHistoryReplay)
		else
			startHistoryReplay()
		end
	end
end

return createTextChatServiceBridge