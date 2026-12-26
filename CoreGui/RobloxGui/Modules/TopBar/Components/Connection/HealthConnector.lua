local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)

local parent = script.Parent.Parent
local parent2 = parent.Parent

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeHealthBar = CoreGuiCommon.Flags.FFlagTopBarSignalizeHealthBar

local SetIsDead = require(parent2.Actions.SetIsDead)
local UpdateHealth = require(parent2.Actions.UpdateHealth)

local EventConnection = require(parent2.Parent.Common.EventConnection)

local localPlayer = Players.LocalPlayer
while not localPlayer do
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	localPlayer = Players.LocalPlayer
end

local HealthConnector = Roact.PureComponent:extend("HealthConnector")

HealthConnector.validateProps = t.strictInterface({
	setIsDead = t.callback,
	updateHealth = t.callback,
})

function HealthConnector:init()
	self:setState({ character = nil, humanoid = nil })
end

function HealthConnector:didMount()
	local character = localPlayer.Character
	local humanoid
	if character then
		humanoid = character:FindFirstChildOfClass("Humanoid")
	end

	self:setState({
		character = character,
		humanoid = humanoid,
	})
end

function HealthConnector:render()
	local v = ({})

	if self.state.humanoid then
		v.HealthChangedConnection = Roact.createElement(EventConnection, {
			event = self.state.humanoid.HealthChanged,
			callback = function(_)
				self.props.updateHealth(self.state.humanoid.Health, self.state.humanoid.MaxHealth)
			end,
		})

		v.HumanoidDiedConnection = Roact.createElement(EventConnection, {
			event = self.state.humanoid.Died,
			callback = function()
				self.props.setIsDead(true)
			end,
		})
	elseif self.state.character then
		v.ChildAddedConnection = Roact.createElement(EventConnection, {
			event = self.state.character.ChildAdded,
			callback = function(humanoid)
				if humanoid:IsA("Humanoid") then
					self:setState({ humanoid = humanoid })
				end
			end,
		})
	end

	v.CharacterAddedConnection = Roact.createElement(EventConnection, {
		event = localPlayer.CharacterAdded,
		callback = function(character)
			self:setState({
				humanoid = character:FindFirstChildOfClass("Humanoid") or Roact.None,
				character = character,
			})
			self.props.setIsDead(false)
		end,
	})

	v.CharacterRemovingConnection = Roact.createElement(EventConnection, {
		event = localPlayer.CharacterRemoving,
		callback = function()
			self:setState({
				humanoid = Roact.None,
				character = Roact.None,
			})
		end,
	})

	return Roact.createFragment(v)
end

function HealthConnector:didUpdate(_, p)
	if self.state.humanoid == nil then
		self.props.updateHealth(0, 0)
	elseif self.state.humanoid ~= p.humanoid then
		self.props.setIsDead(false)
		self.props.updateHealth(self.state.humanoid.Health, self.state.humanoid.MaxHealth)
	end

	if self.state.character and self.state.character ~= p.character then
		local humanoid = self.state.character:FindFirstChildWhichIsA("Humanoid")
		if humanoid and humanoid ~= self.state.humanoid then
			self:setState({ humanoid = humanoid })
		end
	end
end

local function mapDispatchToProps(callback)
	return {
		setIsDead = function(isDead)
			return callback(SetIsDead(isDead))
		end,

		updateHealth = function(a, b)
			return callback(UpdateHealth(a, b))
		end,
	}
end

if FFlagTopBarSignalizeHealthBar then
	return nil
end
return (RoactRodux.UNSTABLE_connect2(nil, mapDispatchToProps)(HealthConnector))