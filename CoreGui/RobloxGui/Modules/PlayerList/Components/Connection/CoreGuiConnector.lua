local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local UserGameSettings = UserSettings():GetService("UserGameSettings")

local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)
local blockedStatusChangedEvent = BlockingUtility:GetBlockedStatusChangedEvent()

local parent = script.Parent.Parent
local parent2 = parent.Parent

local SetPerformanceStatsVisible = require(parent2.Actions.SetPerformanceStatsVisible)
local SetPlayerIsBlocked = require(parent2.Actions.SetPlayerIsBlocked)

local EventConnection = require(script.Parent.EventConnection)

local CoreGuiConnector = Roact.PureComponent:extend("CoreGuiConnector")

function CoreGuiConnector:didMount()
	self.props.setPerformanceStatsVisible(UserGameSettings.PerformanceStatsVisible)
end

function CoreGuiConnector:render()
	return Roact.createFragment({
		PerformanceStatsChangedConnection = Roact.createElement(EventConnection, {
			event = UserGameSettings.PerformanceStatsVisibleChanged,
			callback = function(performanceStatsVisible)
				self.props.setPerformanceStatsVisible(performanceStatsVisible)
			end,
		}),

		BlockedStatusChangedConnection = Roact.createElement(EventConnection, {
			event = blockedStatusChangedEvent,
			callback = function(userId, p)
				local player = Players:GetPlayerByUserId(userId)
				if player then
					self.props.setPlayerIsBlocked(player, p)
				end
			end,
		}),
	})
end

local function mapDispatchToProps(callback)
	return {
		setPerformanceStatsVisible = function(performanceStatsVisible)
			return callback(SetPerformanceStatsVisible(performanceStatsVisible))
		end,

		setPlayerIsBlocked = function(player, p)
			return callback(SetPlayerIsBlocked(player, p))
		end,
	}
end

return RoactRodux.connect(nil, mapDispatchToProps)(CoreGuiConnector)