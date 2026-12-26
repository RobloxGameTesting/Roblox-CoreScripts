local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local Rodux = require(parent.Rodux)
local Dictionary = require(parent.llama).Dictionary
local None = require(parent.llama).None
local result = require(ExpChatShared.Logger):new("ExpChat/Reducers/" .. script.Name)

local GetFFlagTextChatEnableUniverseChatTabs = require(ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs)
local FFlagExpChatFixBackspaceNilTargetChannel = require(ExpChatShared.Flags.FFlagExpChatFixBackspaceNilTargetChannel)

local Actions = ExpChatShared.Actions
local ChatInputBarActivatedTeamMode = require(Actions.ChatInputBarActivatedTeamMode)
local ChatInputBarActivatedWhisperMode = require(Actions.ChatInputBarActivatedWhisperMode)
local ChatInputBarResetTargetChannel = require(Actions.ChatInputBarResetTargetChannel)
local ClientAppLoaded = require(Actions.ClientAppLoaded)
local LocalTeamChanged = require(Actions.LocalTeamChanged)
local LocalTextChannelParticipantRemoved = require(Actions.LocalTextChannelParticipantRemoved)
local TargetTextChannelPropertyChanged = require(Actions.TargetTextChannelPropertyChanged)
local TextChatChannelSelected = require(Actions.TextChatChannelSelected)
local TextChannelCreated = require(Actions.TextChannelCreated)
local TextChannelRemoved = require(Actions.TextChannelRemoved)
local PlayerRemoved = require(Actions.PlayerRemoved)
local UniverseChatChannelSelected = require(Actions.UniverseChatChannelSelected)

local v = {
	allTextChannels = {},
	targetTextChannel = nil,
	selectedChannelName = nil,
	currentTeam = nil,
}

local function getTeamTextChannelFromTeam(allTextChannels, team) -- 2 equivalent calls inferred from this helper
	local text = "RBXTeam" .. team.TeamColor.Name
	for k, allTextChannel in pairs(allTextChannels) do
		if k == text then
			return allTextChannel
		end
	end

	return nil
end

return Rodux.createReducer(v, {
	[ClientAppLoaded.name] = function(p, p2)
		return Dictionary.join(p, {
			currentTeam = if p2.team == nil then None else p2.team,
		})
	end,

	[TextChannelCreated.name] = function(p, p2)
		result:trace("TextChannelCreated: {}", p2.textChannel.Name)
		return Dictionary.join(p, {
			allTextChannels = Dictionary.join(p.allTextChannels, {
				[p2.textChannel.Name] = p2.textChannel,
			}),
		})
	end,

	[TextChannelRemoved.name] = function(p, p2)
		local allTextChannels = Dictionary.removeKey(p.allTextChannels, p2.textChannel.Name)
		local targetTextChannel
		if p2.textChannel == p.targetTextChannel then
			targetTextChannel = allTextChannels.RBXGeneral or None
		else
			targetTextChannel = p.targetTextChannel
		end

		return Dictionary.join(p, {
			allTextChannels = allTextChannels,
			targetTextChannel = targetTextChannel,
		})
	end,

	[LocalTextChannelParticipantRemoved.name] = function(p, p2)
		return Dictionary.join(p, {
			targetTextChannel = if p2.textChannel == p.targetTextChannel
				then (if p2.textChannel == p.allTextChannels.RBXGeneral then None else p.allTextChannels.RBXGeneral or None)
				else p.targetTextChannel,
		})
	end,

	[TargetTextChannelPropertyChanged.name] = function(p, p2)
		result:trace("TargetTextChannelPropertyChanged dispatched")

		if p2.textChannel == nil then
			return p
		end

		if GetFFlagTextChatEnableUniverseChatTabs() then
			return Dictionary.join(p, {
				targetTextChannel = p2.textChannel,
				selectedChannelName = p2.textChannel.Name,
			})
		end

		return Dictionary.join(p, {
			targetTextChannel = if p2.textChannel == nil then None else p2.textChannel,
		})
	end,

	[TextChatChannelSelected.name] = function(p, p2)
		result:trace("TextChatChannelSelected dispatched: {}", p2.channelName)

		local targetTextChannel = p.allTextChannels[p2.channelName]
		if targetTextChannel == nil then
			return p
		end

		return Dictionary.join(p, {
			targetTextChannel = targetTextChannel,
			selectedChannelName = p2.channelName,
		})
	end,

	[LocalTeamChanged.name] = function(p, p2)
		if p2.team then
			result:trace("LocalTeamChanged dispatched with team: {}", p2.team.Name)

			if p.targetTextChannel and string.find(p.targetTextChannel.Name, "^RBXTeam") then
				local teamTextChannel = getTeamTextChannelFromTeam(p.allTextChannels, p2.team) -- inferred equivalent call

				return Dictionary.join(p, {
					currentTeam = p2.team,
					targetTextChannel = if teamTextChannel == nil then p.allTextChannels.RBXGeneral else teamTextChannel,
				})
			end
			return Dictionary.join(p, { currentTeam = p2.team })
		end

		result:trace("LocalTeamChanged dispatched with no team")
		local start = p.targetTextChannel and string.find(p.targetTextChannel.Name, "^RBXTeam")
		if start then
			return Dictionary.join(p, {
				currentTeam = None,
				targetTextChannel = p.allTextChannels.RBXGeneral or p.targetTextChannel,
			})
		end
		return Dictionary.join(p, { currentTeam = None })
	end,

	[ChatInputBarActivatedTeamMode.name] = function(p, _)
		if p.currentTeam == nil then
			result:trace("ChatInputBarActivatedTeamMode but not on a team")
			return p
		end

		assert(p.currentTeam, "This should be unreachable")

		local teamTextChannel = getTeamTextChannelFromTeam(p.allTextChannels, p.currentTeam) -- inferred equivalent call
		result:trace(
			"ChatInputBarActivatedTeamMode - set targetTextChannel to {}",
			teamTextChannel and teamTextChannel.Name or "nil"
		)

		if teamTextChannel == nil then
			return p
		end

		return Dictionary.join(p, {
			targetTextChannel = if teamTextChannel == nil then None else teamTextChannel,
		})
	end,

	[ChatInputBarResetTargetChannel.name] = function(p, p2)
		if FFlagExpChatFixBackspaceNilTargetChannel and p2.isGlobalTabActive then
			return Dictionary.join(p, { targetTextChannel = None })
		end
		return Dictionary.join(p, {
			targetTextChannel = p.allTextChannels.RBXGeneral or p.targetTextChannel,
		})
	end,

	[ChatInputBarActivatedWhisperMode.name] = function(p, p2)
		result:trace(
			"ChatInputBarActivatedTeamMode - set targetTextChannel to {}",
			p2.textChannel and p2.textChannel.Name or "nil"
		)

		if p2.textChannel == nil then
			return p
		end

		return Dictionary.join(p, {
			allTextChannels = Dictionary.join(p.allTextChannels, {
				[p2.textChannel.Name] = p2.textChannel,
			}),
			targetTextChannel = p2.textChannel,
		})
	end,

	[PlayerRemoved.name] = function(p, p2)
		local function isRemovedPlayerInWhisperChannel(text) -- 2 equivalent calls inferred from this helper
			return string.find(text, "RBXWhisper:") and string.find(text, p2.userId)
		end

		local targetTextChannel = p.targetTextChannel
		if targetTextChannel and isRemovedPlayerInWhisperChannel(targetTextChannel.Name) then -- inferred equivalent call
			targetTextChannel = p.allTextChannels.RBXGeneral
		end

		local filtered = Dictionary.filter(p.allTextChannels, function(_, text)
			return not isRemovedPlayerInWhisperChannel(text) -- inferred equivalent call
		end)

		return Dictionary.join(p, {
			targetTextChannel = targetTextChannel,
			allTextChannels = filtered,
		})
	end,

	[UniverseChatChannelSelected.name] = function(p, p2)
		result:trace("UniverseChatChannelSelected dispatched: {}", p2.channelName)

		return Dictionary.join(p, {
			targetTextChannel = None,
			selectedChannelName = p2.channelName,
		})
	end,
})