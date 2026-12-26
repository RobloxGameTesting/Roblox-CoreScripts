local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local Signals = require(CorePackages.Packages.Signals)
local Otter = require(CorePackages.Packages.Otter)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local CachedPolicyService = require(CorePackages.Workspace.Packages.CachedPolicyService)

local Modules = RobloxGui:FindFirstChild("Modules")
local Common = Modules:FindFirstChild("Common")

local parent = script.Parent.Parent
local parent2 = parent.Parent
local Constants = require(parent2.Constants)

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeHealthBar = CoreGuiCommon.Flags.FFlagTopBarSignalizeHealthBar
local FFlagUseNewHurtOverlayImage = CoreGuiCommon.Flags.FFlagUseNewHurtOverlayImage
local FFlagUseNewHurtOverlayAnimation = CoreGuiCommon.Flags.FFlagUseNewHurtOverlayAnimation

local options = {
	frequency = 0.75,
	dampingRatio = 1,
}

local color = Color3.fromRGB(187, 0, 4)
local white = Color3.new(1, 1, 1)

local HurtOverlay = Roact.PureComponent:extend("HurtOverlay")

HurtOverlay.validateProps = t.strictInterface(if FFlagTopBarSignalizeHealthBar then {} else {
	healthEnabled = t.boolean,
	health = t.number,
	maxHealth = t.number,
	isDead = t.boolean,
})

function HurtOverlay:init()
	self.animationBinding, self.animationBindingUpdate = Roact.createBinding(0)

	if not FFlagUseNewHurtOverlayAnimation then
		self.positionBinding = self.animationBinding:map(function(value)
			return UDim2.new(-10 * value, 0, -10 * value, 0)
		end)
		self.sizeBinding = self.animationBinding:map(function(value)
			return UDim2.new(1 + 19 * value, 0, 1 + 19 * value, 0)
		end)
	end

	if FFlagTopBarSignalizeHealthBar then
		self.isAnimating, self.setIsAnimating = Roact.createBinding(false)
		self.health, self.setHealth = Roact.createBinding(Constants.InitialHealth)
		self.maxHealth, self.setMaxHealth = Roact.createBinding(Constants.InitialHealth)
		self.isDead, self.setIsDead = Roact.createBinding(false)
		self.prevHealth = self.health:getValue()
		self.prevIsDead = self.isDead:getValue()

		self.showHurtOverlay = Roact.joinBindings({ self.isAnimating, self.health, self.maxHealth, self.isDead }):map(function(list)
			local item = list[1]
			local prevHealth = list[2]
			local item2 = list[3]
			local prevIsDead = list[4]
			local prevHealth2 = self.prevHealth
			local prevIsDead2 = self.prevIsDead

			self.prevHealth = prevHealth
			self.prevIsDead = prevIsDead

			if
				prevHealth < prevHealth2
				and (not prevIsDead or not prevIsDead2)
				and (prevHealth2 - prevHealth) / item2 >= Constants.HealthPercentForOverlay
			then
				if FFlagUseNewHurtOverlayAnimation then
					self.setIsAnimating(true)
					self.motor:setGoal(Otter.ease(0, { duration = 0.1 }))
					self.motor:start()
				else
					self.motor:setGoal(Otter.instant(0))
					self.motor:step(0)
					self.motor:setGoal(Otter.spring(1, options))
					self.motor:start()
					self.setIsAnimating(true)
				end
				return true
			end

			return item
		end)

		if CoreGuiCommon.Stores.GetLocalHumanoidStore then
			self.localHumanoidStore = CoreGuiCommon.Stores.GetLocalHumanoidStore(false)
			self.disposeHealthConnection = Signals.createEffect(function(p)
				local healthValue = self.localHumanoidStore.getHealthValue(p)

				self.setHealth(healthValue.health or Constants.InitialHealth)
				self.setMaxHealth(healthValue.maxHealth or Constants.InitialHealth)
				self.setIsDead(healthValue.isDead)
			end)
		end
	else
		self.state = { isAnimating = false }
	end

	self.motor = Otter.createSingleMotor(if FFlagUseNewHurtOverlayAnimation then 1 else 0)
	self.motor:onStep(function(p)
		self.animationBindingUpdate(p)
	end)
	self.motor:onComplete(if FFlagUseNewHurtOverlayAnimation then function(p)
		if p == 0 then
			self.motor:setGoal(Otter.ease(1, { duration = 0.5 }))
			self.motor:start()
		elseif p == 1 then
			if FFlagTopBarSignalizeHealthBar then
				self.setIsAnimating(false)
			else
				self:setState({ isAnimating = false })
			end
		end
	end else function()
		if FFlagTopBarSignalizeHealthBar then
			self.setIsAnimating(false)
		else
			self:setState({ isAnimating = false })
		end
	end)

	if FFlagTopBarSignalizeHealthBar then
		local function getHealthEnabled() -- 1 equivalent call inferred from this helper
			return StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Health)
		end

		self.coreGuiChangedSignalConn = StarterGui.CoreGuiChangedSignal:Connect(
			function(coreGuiType, mountHurtOverlay: boolean)
				if coreGuiType == Enum.CoreGuiType.Health or coreGuiType == Enum.CoreGuiType.All then
					self:setState({ mountHurtOverlay = mountHurtOverlay })
				end
			end
		)
		self:setState({ mountHurtOverlay = getHealthEnabled() }) -- inferred equivalent call
	end
end

function HurtOverlay:renderOverlay()
	local isAnimating
	if not FFlagTopBarSignalizeHealthBar then
		isAnimating = self.props.healthEnabled and self.state.isAnimating
	end

	local image = FFlagUseNewHurtOverlayImage and "rbxasset://textures/ui/TopBar/HurtOverlayAsset.png"
		or "rbxasset://textures/ui/TopBar/WhiteOverlayAsset.png"
	local imageColor = color
	if CachedPolicyService:IsSubjectToChinaPolicies() then
		imageColor = white
	end

	return Roact.createElement("ImageLabel", {
		Visible = if FFlagTopBarSignalizeHealthBar then self.showHurtOverlay else isAnimating,
		BackgroundTransparency = 1,
		Image = image,
		ImageColor3 = imageColor,
		ImageTransparency = if FFlagUseNewHurtOverlayAnimation then self.animationBinding else nil,
		Size = if FFlagUseNewHurtOverlayAnimation then UDim2.fromScale(1, 1) else self.sizeBinding,
		AnchorPoint = if FFlagUseNewHurtOverlayAnimation then Vector2.new(0.5, 0.5) else nil,
		Position = if FFlagUseNewHurtOverlayAnimation then UDim2.fromScale(0.5, 0.5) else self.positionBinding,
	})
end

function HurtOverlay:render()
	if FFlagTopBarSignalizeHealthBar then
		return if self.state.mountHurtOverlay then self:renderOverlay() else nil
	end
	return self:renderOverlay()
end

function HurtOverlay:didUpdate(p, _)
	if FFlagTopBarSignalizeHealthBar then
		return
	end

	if
		self.props.health < p.health
		and (not self.props.isDead or not p.isDead)
		and (p.health - self.props.health) / self.props.maxHealth >= Constants.HealthPercentForOverlay
	then
		self.motor:setGoal(Otter.instant(0))
		self.motor:step(0)
		self.motor:setGoal(Otter.spring(1, options))
		self.motor:start()
		self:setState({ isAnimating = true })
	end
end

if FFlagTopBarSignalizeHealthBar then
	function HurtOverlay:onUnmount()
		self.coreGuiChangedSignalConn:Disconnect()
		self.disposeHealthConnection()
	end
end

local function mapStateToProps(props)
	return {
		health = props.health.currentHealth,
		maxHealth = props.health.maxHealth,
		isDead = props.health.isDead,
		healthEnabled = props.coreGuiEnabled[Enum.CoreGuiType.Health],
	}
end

if FFlagTopBarSignalizeHealthBar then
	return HurtOverlay
end
return RoactRodux.UNSTABLE_connect2(mapStateToProps, nil)(HurtOverlay)