local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local PerfUtils = require(RobloxGui.Modules.Common.PerfUtils)

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)

local parent = script.Parent.Parent
local parent2 = parent.Parent

local SetMenuOpen = require(parent2.Actions.SetMenuOpen)
local SetRespawnBehaviour = require(parent2.Actions.SetRespawnBehaviour)

local EventConnection = require(parent2.Parent.Common.EventConnection)

local robloxGui = CoreGui:WaitForChild("RobloxGui")
local isNewInGameMenuEnabled = require(robloxGui.Modules.isNewInGameMenuEnabled)

local GetFFlagEnableInGameMenuDurationLogger = require(robloxGui.Modules.Common.Flags.GetFFlagEnableInGameMenuDurationLogger)

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeMenuOpen = CoreGuiCommon.Flags.FFlagTopBarSignalizeMenuOpen
local FFlagTopBarDeprecateRespawnRodux = require(parent2.Flags.FFlagTopBarDeprecateRespawnRodux)

local MenuConnector = Roact.PureComponent:extend("MenuConnector")

MenuConnector.validateProps = t.strictInterface({
	setMenuOpen = if FFlagTopBarSignalizeMenuOpen then nil else t.callback,

	setRespawnBehaviour = t.callback,
})

function MenuConnector:didMount()
	if isNewInGameMenuEnabled() then
		local InGameMenuInit = require(robloxGui.Modules.InGameMenuInit)
		if not FFlagTopBarSignalizeMenuOpen then
			self.props.setMenuOpen(InGameMenuInit.getOpen())
		end

		local respawnBehaviour, v = InGameMenuInit.getRespawnBehaviour()
		self.props.setRespawnBehaviour(respawnBehaviour, v)
	else
		local SettingsHub = require(robloxGui.Modules.Settings.SettingsHub)
		if not FFlagTopBarSignalizeMenuOpen then
			self.props.setMenuOpen(SettingsHub:GetVisibility())
		end

		local respawnBehaviour, v = SettingsHub:GetRespawnBehaviour()
		self.props.setRespawnBehaviour(respawnBehaviour, v)
	end
end

function MenuConnector:render()
	if isNewInGameMenuEnabled() then
		local InGameMenuInit = require(robloxGui.Modules.InGameMenuInit)
		local openChangedEvent = InGameMenuInit.getOpenChangedEvent()

		local respawnBehaviourChangedEvent = InGameMenuInit.getRespawnBehaviourChangedEvent()

		return Roact.createFragment({
			MenuOpenChangedConnection = if FFlagTopBarSignalizeMenuOpen
				then nil
				else Roact.createElement(EventConnection, {
					event = openChangedEvent.Event,
					callback = function(menuOpen)
						self.props.setMenuOpen(menuOpen)
					end,
				}),

			RespawnBehaviourConnection = Roact.createElement(EventConnection, {
				event = respawnBehaviourChangedEvent.Event,
				callback = function(a, b)
					self.props.setRespawnBehaviour(a, b)
				end,
			}),
		})
	end
	local SettingsHub = require(robloxGui.Modules.Settings.SettingsHub)
	local settingsShowEvent = SettingsHub.SettingsShowEvent

	local respawnBehaviourChangedEvent = SettingsHub.RespawnBehaviourChangedEvent

	return Roact.createFragment({
		MenuOpenChangedConnection = if FFlagTopBarSignalizeMenuOpen
			then nil
			else Roact.createElement(EventConnection, {
				event = settingsShowEvent.Event,
				callback = function(menuOpen)
					if GetFFlagEnableInGameMenuDurationLogger() and menuOpen then
						PerfUtils.menuOpenBegin()
					end
					self.props.setMenuOpen(menuOpen)
				end,
			}),

		RespawnBehaviourConnection = Roact.createElement(EventConnection, {
			event = respawnBehaviourChangedEvent.Event,
			callback = function(a, b)
				self.props.setRespawnBehaviour(a, b)
			end,
		}),
	})
end

local function mapDispatchToProps(callback)
	return {
		setMenuOpen = if FFlagTopBarSignalizeMenuOpen
			then nil
			else function(p)
				return callback(SetMenuOpen(p))
			end,

		setRespawnBehaviour = if FFlagTopBarDeprecateRespawnRodux
			then nil
			else function(a, b)
				return callback(SetRespawnBehaviour(a, b))
			end or nil,
	}
end

return RoactRodux.UNSTABLE_connect2(nil, mapDispatchToProps)(MenuConnector)