local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)

local parent = script.Parent.Parent
local parent2 = parent.Parent

local FFlagTopBarDeprecateMoreMenuRodux = require(parent2.Flags.FFlagTopBarDeprecateMoreMenuRodux)

if FFlagTopBarDeprecateMoreMenuRodux then
	return nil
end

local SetBackpackOpen = require(parent2.Actions.SetBackpackOpen)
local SetEmotesOpen = require(parent2.Actions.SetEmotesOpen)
local SetLeaderboardOpen = require(parent2.Actions.SetLeaderboardOpen)
local SetEmotesEnabled = require(parent2.Actions.SetEmotesEnabled)

local EventConnection = require(parent2.Parent.Common.EventConnection)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local FFlagEnableNewBackpack = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableNewBackpack
local BackpackScript = if not FFlagEnableNewBackpack then require(RobloxGui.Modules.BackpackScript) else nil
local features = if FFlagEnableNewBackpack then require(CorePackages.Workspace.Packages.System).Features else nil
local EmotesMenuMaster = require(RobloxGui.Modules.EmotesMenu.EmotesMenuMaster)
local PlayerListManager = require(RobloxGui.Modules.PlayerList.PlayerListManager)

local OpenUIConnector = Roact.PureComponent:extend("OpenUIConnector")

OpenUIConnector.validateProps = t.strictInterface({
	setBackpackOpen = t.callback,
	setEmotesOpen = t.callback,
	setLeaderboardOpen = t.callback,

	setEmotesEnabled = t.callback,
})

function OpenUIConnector:didMount()
	self.props.setLeaderboardOpen(PlayerListManager:GetSetVisible())

	if FFlagEnableNewBackpack then
		self.props.setBackpackOpen(features.getVisibility(features.FeatureName.Backpack))
		self.disposeBackpackListener = features.onVisibilityChanged(
			features.FeatureName.Backpack,
			function(backpackOpen)
				self.props.setBackpackOpen(backpackOpen)
			end
		)
	else
		self.props.setBackpackOpen(BackpackScript.IsOpen)
	end
	self.props.setEmotesOpen(EmotesMenuMaster:isOpen())
	self.props.setEmotesEnabled(EmotesMenuMaster.MenuIsVisible)
end

function OpenUIConnector:willUnmount()
	if self.disposeBackpackListener then
		self.disposeBackpackListener()
		self.disposeBackpackListener = nil
	end
end

function OpenUIConnector:render()
	local setVisibleChangedEvent = PlayerListManager:GetSetVisibleChangedEvent()

	return Roact.createFragment({
		LeaderboardOpenChangedConnection = Roact.createElement(EventConnection, {
			event = setVisibleChangedEvent.Event,
			callback = function(leaderboardOpen)
				self.props.setLeaderboardOpen(leaderboardOpen)
			end,
		}),

		BackpackOpenChangedConnection = if not FFlagEnableNewBackpack
			then Roact.createElement(EventConnection, {
				event = BackpackScript.StateChanged.Event,
				callback = function(backpackOpen)
					self.props.setBackpackOpen(backpackOpen)
				end,
			})
			else nil,

		EmotesOpenChangedConnection = Roact.createElement(EventConnection, {
			event = EmotesMenuMaster.EmotesMenuToggled.Event,
			callback = function(emotesOpen)
				self.props.setEmotesOpen(emotesOpen)
			end,
		}),

		EmotesEnabledChangedConnection = Roact.createElement(EventConnection, {
			event = EmotesMenuMaster.MenuVisibilityChanged.Event,
			callback = function(emotesEnabled)
				self.props.setEmotesEnabled(emotesEnabled)
			end,
		}),
	})
end

local function mapDispatchToProps(callback)
	return {
		setBackpackOpen = function(backpackOpen)
			return callback(SetBackpackOpen(backpackOpen))
		end,

		setEmotesOpen = function(emotesOpen)
			return callback(SetEmotesOpen(emotesOpen))
		end,

		setLeaderboardOpen = function(leaderboardOpen)
			return callback(SetLeaderboardOpen(leaderboardOpen))
		end,

		setEmotesEnabled = function(emotesEnabled)
			return callback(SetEmotesEnabled(emotesEnabled))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(nil, mapDispatchToProps)(OpenUIConnector)