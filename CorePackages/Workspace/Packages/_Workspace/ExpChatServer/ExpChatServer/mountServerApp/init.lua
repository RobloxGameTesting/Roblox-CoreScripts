local Players = game:GetService("Players")
local Teams = game:GetService("Teams")
local TextChatService = game:GetService("TextChatService")
local ExpChatServer = script:FindFirstAncestor("ExpChatServer")
local parent = ExpChatServer.Parent

local List = require(parent.llama).List
local ExpChatShared = require(parent.ExpChatShared)
local SharedFlags = require(parent.SharedFlags)

local createDispatchRemoteFunction = require(ExpChatServer.createDispatchRemoteFunction)
local createStore = require(script.createStore)
local watchForErrors = ExpChatShared.watchForErrors

local countParticipantsInTextChannel = ExpChatShared.countParticipantsInTextChannel

local Actions = ExpChatShared.Actions
local PlayerAdded = Actions.PlayerAdded
local PlayerRemoved = Actions.PlayerRemoved

local Commands = ExpChatShared.Commands
local Config = ExpChatShared.Config

local Analytics = ExpChatShared.Analytics
local result = ExpChatShared.Logger:new("ExpChat/" .. script.Name)

local getFFlagExpChatAlwaysRunTCS = SharedFlags.getFFlagExpChatAlwaysRunTCS
local FFlagExpChatAddUserAsyncNilCheck = ExpChatShared.Flags.FFlagExpChatAddUserAsyncNilCheck
local markTextChannelAsDefault = ExpChatShared.markTextChannelAsDefault
local defineFastFlag = game:DefineFastFlag("ExpChatBackfillTeamChannels", false)
local defineFastFlag2 = game:DefineFastFlag("ExpChatBackfillTeamChannelsParentCheck", false)

local function fn() -- 3 equivalent calls inferred from this helper
	local filtered = List.filter(TextChatService:GetDescendants(), function(textChannel)
		return textChannel:IsA("TextChannel")
	end)

	return #filtered
end

local function fn2() -- 1 equivalent call inferred from this helper
	local filtered = List.filter(TextChatService:GetDescendants(), function(textChatCommand)
		return textChatCommand:IsA("TextChatCommand")
	end)

	return #filtered
end

return function(p)
	result:trace("mountServerApp started")

	local store = createStore()
	createDispatchRemoteFunction()

	if p and p.analytics then
		Analytics.with(p.analytics)
	end

	watchForErrors(game:GetService("ScriptContext"), p.script, true)

	local channels = {}

	if TextChatService.CreateDefaultTextChannels then
		result:trace("Creating default TextChannels")

		local textChannels = Instance.new("Folder")
		textChannels.Name = "TextChannels"
		textChannels.Parent = TextChatService

		local function findChannel(name)
			for _, textChannel in pairs(TextChatService:GetDescendants()) do
				if textChannel:IsA("TextChannel") and textChannel.Name == name then
					return textChannel
				end
			end

			return nil
		end

		local function addChannel(name) -- 6 equivalent calls inferred from this helper
			local channel = findChannel(name)

			if not channel then
				channel = Instance.new("TextChannel")
				channel.Name = name
				markTextChannelAsDefault(channel)
				channel.Parent = textChannels
			end

			return channel
		end

		local function findTextSourceFromChannelWithUserId(channel, userId)
			for _, textSource in pairs(channel:GetChildren()) do
				if textSource:IsA("TextSource") and textSource.UserId == userId then
					return textSource
				end
			end

			return nil
		end

		local function createTeamChannel(team)
			local channel = addChannel("RBXTeam" .. tostring(team.TeamColor.Name)) -- inferred equivalent call
			result:debug("Creating team TextChannel: {}", channel.Name)

			team.PlayerAdded:Connect(function(player)
				local channel = addChannel("RBXTeam" .. tostring(team.TeamColor.Name)) -- inferred equivalent call
				local userAsync = channel:AddUserAsync(player.UserId)

				if FFlagExpChatAddUserAsyncNilCheck then
					if userAsync ~= nil then
						userAsync.CanSend = true
					end
				else
					userAsync.CanSend = true
				end
			end)

			team.PlayerRemoved:Connect(function(player)
				local channel = addChannel("RBXTeam" .. tostring(team.TeamColor.Name)) -- inferred equivalent call
				local textSource = findTextSourceFromChannelWithUserId(channel, player.UserId)
				if textSource then
					textSource:Destroy()
				end
			end)

			local currentDefineFastFlag = defineFastFlag
			if currentDefineFastFlag and defineFastFlag2 then
				currentDefineFastFlag = team.Parent == Teams
			end

			if currentDefineFastFlag then
				for _, player in pairs(team:GetPlayers()) do
					local channel2 = addChannel("RBXTeam" .. tostring(team.TeamColor.Name)) -- inferred equivalent call
					local userAsync = channel2:AddUserAsync(player.UserId)
					if FFlagExpChatAddUserAsyncNilCheck then
						if userAsync ~= nil then
							userAsync.CanSend = true
						end
					else
						userAsync.CanSend = true
					end
				end
			end

			team:GetPropertyChangedSignal("TeamColor"):Connect(function()
				addChannel("RBXTeam" .. tostring(team.TeamColor.Name)).Name = "RBXTeam" .. tostring(team.TeamColor.Name) -- inferred equivalent call
			end)
		end

		for _, team in pairs(Teams:GetTeams()) do
			if team:IsA("Team") then
				createTeamChannel(team)
			end
		end

		Teams.ChildAdded:Connect(function(team)
			if team:IsA("Team") then
				createTeamChannel(team)
			end
		end)

		Teams.ChildRemoved:Connect(function(team)
			if team:IsA("Team") then
				local channel = findChannel("RBXTeam" .. tostring(team.TeamColor.Name))
				if channel then
					result:debug("Destroying team TextChannel: {}", channel.Name)
					channel:Destroy()
				end
			end
		end)

		for k, _ in pairs(Config.DefaultChannelNames) do
			result:trace("Creating default channel: {}", k)
			table.insert(channels, addChannel(k)) -- inferred equivalent call
		end

		local function addPlayerTextSourceToDefaultChannels(player)
			for _, channel in ipairs(channels) do
				result:trace("Adding user {} to TextChannel: {}", tostring(player.UserId), channel.Name)
				local userAsync = channel:AddUserAsync(player.UserId)

				if FFlagExpChatAddUserAsyncNilCheck then
					if userAsync ~= nil and channel.Name == "RBXGeneral" then
						userAsync.CanSend = true
					elseif userAsync ~= nil and channel.Name == "RBXSystem" then
						userAsync.CanSend = false
					end
				elseif channel.Name == "RBXGeneral" then
					userAsync.CanSend = true
				elseif channel.Name == "RBXSystem" then
					userAsync.CanSend = false
				end
			end
		end

		for _, player in pairs(Players:GetPlayers()) do
			if player:IsA("Player") then
				addPlayerTextSourceToDefaultChannels(player)
			end
		end

		Players.PlayerAdded:Connect(addPlayerTextSourceToDefaultChannels)

		Analytics.FireRccAnalyticsWithEventName("DefaultChannelsCreated")
	end

	if TextChatService.CreateDefaultCommands then
		result:trace("Creating default TextChatCommands")
		local textChatCommands = Instance.new("Folder")
		textChatCommands.Name = "TextChatCommands"
		textChatCommands.Parent = TextChatService

		for _, enabledCommand in ipairs(Commands.enabledCommands) do
			local textChatCommand = Instance.new("TextChatCommand")
			textChatCommand.Name = enabledCommand.name
			textChatCommand.PrimaryAlias = enabledCommand.alias[1]
			textChatCommand.SecondaryAlias = enabledCommand.alias[2] or ""
			textChatCommand.Parent = textChatCommands
		end

		Analytics.FireRccAnalyticsWithEventName("DefaultCommandsCreated")
	end
	local loadedChannels = fn() -- inferred equivalent call
	local loadedCommands = fn2() -- inferred equivalent call

	Analytics.FireRccAnalyticsWithEventName("ExperienceChatLoaded", {
		loadedChannels = loadedChannels,
		loadedCommands = loadedCommands,
	})

	if getFFlagExpChatAlwaysRunTCS() then
		Analytics.FireRccAnalyticsDeferred("AutomigratedToTCS", { universeId = game.GameId })
	end

	result:debug("Start watching for new channels and commands")

	TextChatService.DescendantAdded:Connect(function(descendant)
		if descendant:IsA("TextChannel") then
			Analytics.FireRccAnalyticsWithEventName("ChannelCreated", {
				channelName = descendant.Name,
				totalChannels = fn(), -- inferred equivalent call
			})
		elseif descendant:IsA("TextChatCommand") then
			Analytics.FireRccAnalyticsWithEventName("CommandCreated", {
				commandName = descendant.Name,
			})
		elseif descendant:IsA("TextSource") then
			local parent = descendant.Parent
			if parent and parent:IsA("TextChannel") then
				Analytics.FireRccAnalyticsWithEventName("ChannelJoined", {
					channelName = parent.Name,
					totalParticipants = countParticipantsInTextChannel(parent),
				})
			end
		end
	end)

	TextChatService.DescendantRemoving:Connect(function(descendant)
		if descendant:IsA("TextChannel") then
			Analytics.FireRccAnalyticsWithEventName("ChannelRemoved", {
				channelName = descendant.Name,
				totalChannels = fn() - 1, -- inferred equivalent call
			})
		elseif descendant:IsA("TextChatCommand") then
			Analytics.FireRccAnalyticsWithEventName("CommandRemoved", {
				commandName = descendant.Name,
			})
		elseif descendant:IsA("TextSource") then
			local parent = descendant.Parent
			if parent and parent:IsA("TextChannel") then
				Analytics.FireRccAnalyticsWithEventName("ChannelLeft", {
					channelName = parent.Name,
					totalParticipants = countParticipantsInTextChannel(parent),
				})
			end
		end
	end)

	for _, player in pairs(Players:GetPlayers()) do
		store:dispatch(PlayerAdded(player.UserId, player.Name, player.DisplayName))
	end
	Players.PlayerAdded:Connect(function(player)
		store:dispatch(PlayerAdded(player.UserId, player.Name, player.DisplayName))
	end)

	Players.PlayerRemoving:Connect(function(player)
		store:dispatch(PlayerRemoved(player.UserId))
	end)
end