local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local parent = script.Parent.Parent
local parent2 = parent.Parent

local AddPlayer = require(parent2.Actions.AddPlayer)
local RemovePlayer = require(parent2.Actions.RemovePlayer)

local MakePlayerInfoRequests = require(parent2.Thunks.MakePlayerInfoRequests)
local EventConnection = require(script.Parent.EventConnection)
local FFlagBadgeVisibilitySettingEnabled = require(CorePackages.Workspace.Packages.SharedFlags).FFlagBadgeVisibilitySettingEnabled
local FFlagReplacePlayerIconRoduxWithSignal = require(CorePackages.Workspace.Packages.SharedFlags).FFlagReplacePlayerIconRoduxWithSignal
local defineFastFlag = game:DefineFastFlag("DeferPlayerInfoRequests", false)
local PlayerIconInfoStore = require(CorePackages.Workspace.Packages.PlayerIconInfoStore)
local playerIconInfoStore = PlayerIconInfoStore.PlayerIconInfoStore
local PlayerServiceConnector = Roact.PureComponent:extend("PlayerServiceConnector")

function PlayerServiceConnector:didMount()
	local players = Players:GetPlayers()
	for _, player in ipairs(players) do
		self.props.addPlayer(player)
		self.props.makePlayerInfoRequests(player)
	end

	if FFlagBadgeVisibilitySettingEnabled then
		spawn(function()
			local sendPlayerProfileSettings = RobloxReplicatedStorage:WaitForChild(
				"SendPlayerProfileSettings",
				math.huge
			)
			self.sendPlayerProfileSettingsConnection = sendPlayerProfileSettings.OnClientEvent:Connect(function(p: string)
				local userId = tonumber(p)
				local player = Players:GetPlayerByUserId(userId)
				if player then
					if defineFastFlag then
						task.defer(function()
							self.props.makePlayerInfoRequests(player)
						end)
					else
						self.props.makePlayerInfoRequests(player)
					end
				end
			end)
		end)
	end
end

function PlayerServiceConnector:render()
	return Roact.createFragment({
		PlayerAddedConnection = Roact.createElement(EventConnection, {
			event = Players.PlayerAdded,
			callback = function(p)
				self.props.addPlayer(p)
				self.props.makePlayerInfoRequests(p)
			end,
		}),

		PlayerRemovingConnection = Roact.createElement(EventConnection, {
			event = Players.PlayerRemoving,
			callback = function(p)
				self.props.removePlayer(p)
			end,
		}),
	})
end

function PlayerServiceConnector:willUnmount()
	local players = Players:GetPlayers()
	for _, player in ipairs(players) do
		self.props.removePlayer(player)
	end

	if FFlagBadgeVisibilitySettingEnabled and self.sendPlayerProfileSettingsConnection then
		self.sendPlayerProfileSettingsConnection:Disconnect()
	end
end

local function mapDispatchToProps(callback)
	return {
		addPlayer = function(player)
			return callback(AddPlayer(player))
		end,

		makePlayerInfoRequests = function(player)
			return callback(MakePlayerInfoRequests(player))
		end,

		removePlayer = function(node)
			if FFlagReplacePlayerIconRoduxWithSignal then
				playerIconInfoStore.removePlayer(node.UserId)
			end
			return callback(RemovePlayer(node))
		end,
	}
end

return RoactRodux.connect(nil, mapDispatchToProps)(PlayerServiceConnector)