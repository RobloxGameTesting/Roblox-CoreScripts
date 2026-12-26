local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")

local CorePackages = game:GetService("CorePackages")
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableGlobalChatAbuseReporting = SharedFlags.FFlagEnableGlobalChatAbuseReporting
local FFlagAbuseReportAttributedRBXSystemMessages = SharedFlags.FFlagAbuseReportAttributedRBXSystemMessages

local ExpChatMessageHelpers = {}

ExpChatMessageHelpers.CHANNEL_GENERAL = "RBXGeneral"
ExpChatMessageHelpers.CHANNEL_GLOBAL = "RBXGlobal"

function ExpChatMessageHelpers.areChannelTabsEnabled()
	local channelTabsConfiguration = TextChatService:FindFirstChildOfClass("ChannelTabsConfiguration")
	return channelTabsConfiguration ~= nil and channelTabsConfiguration.Enabled
end

function ExpChatMessageHelpers.localizeString(p, p2: string)
	if not p then
		return p2
	end
	local success, result = pcall(p.TranslateGameText, p, game, p2)
	return if success and type(result) == "string" then result else p2
end

function ExpChatMessageHelpers.isSystemMessage(options): boolean
	if
		not FFlagAbuseReportAttributedRBXSystemMessages
		and options.textChannel
		and options.textChannel.Name == "RBXSystem"
	then
		return true
	end
	return not options.userId or options.userId == "0"
end

function ExpChatMessageHelpers.formatChannelLabel(text: string, instance)
	if string.find(text, "RBXGeneral") then
		return "General"
	elseif string.find(text, "^RBXTeam") then
		return "Team"
	elseif string.find(text, "^RBXWhisper") then
		if instance and Players.LocalPlayer then
			for _, textSource in ipairs(instance:GetChildren()) do
				if textSource:IsA("TextSource") then
					local player = Players:GetPlayerByUserId(textSource.UserId)
					if player and player ~= Players.LocalPlayer then
						return player.DisplayName
					end
				end
			end
		end
		return "Whisper"
	elseif FFlagEnableGlobalChatAbuseReporting and text == "RBXGlobal" then
		return "Global"
	end
	return text
end

function ExpChatMessageHelpers.formatMessageLabel(options)
	local prefixText = options.prefixText or ""
	local text = options.text or ""
	return if #prefixText > 0 then prefixText .. " " .. text else text
end

function ExpChatMessageHelpers.getMessageUsername(options)
	local userId = tonumber(options.userId)

	if userId and userId ~= 0 then
		local player = Players:GetPlayerByUserId(userId)
		if player then
			return player.Name
		end
	end

	local textChatMessageInstance = options.textChatMessageInstance
	if textChatMessageInstance then
		local textSource = textChatMessageInstance.TextSource
		if textSource and textSource.Username and #textSource.Username > 0 then
			return textSource.Username
		end
	end

	return nil
end

function ExpChatMessageHelpers.collectItems(dict, list)
	local items = {}
	for _, item in ipairs(list) do
		local options = dict[item]
		if options and not ExpChatMessageHelpers.isSystemMessage(options) then
			table.insert(items, {
				id = options.messageId,
				label = ExpChatMessageHelpers.formatMessageLabel(options),
				meta = {
					textChannel = options.textChannel,
					userId = tostring(options.userId),
					presetId = options.presetId,
					presetChatVersion = options.presetChatVersion,
					username = ExpChatMessageHelpers.getMessageUsername(options),
				},
			})
		end
	end
	return items
end

function ExpChatMessageHelpers.annotateWhisperItems(list, byId, p: string)
	for _, item in ipairs(list) do
		local entry = byId[item.id]
		if
			entry
			and entry.textChannel
			and typeof(entry.textChannel.Name) == "string"
			and string.sub(entry.textChannel.Name, 1, 10) == "RBXWhisper"
		then
			item.label = string.format("[%s] %s", p, item.label)
		end
	end
end

return ExpChatMessageHelpers