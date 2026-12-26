local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Workspace = game:GetService("Workspace")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local Signals = require(CorePackages.Packages.Signals)
local Display = require(CorePackages.Workspace.Packages.Display)

local parent = script.Parent.Parent
local parent2 = parent.Parent
local Constants = require(parent2.Constants)

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)

local TenFootInterface = require(RobloxGui.Modules.TenFootInterface)
local SetKeepOutArea = require(parent2.Actions.SetKeepOutArea)
local RemoveKeepOutArea = require(parent2.Actions.RemoveKeepOutArea)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagTopBarSignalizeHealthBar = CoreGuiCommon.Flags.FFlagTopBarSignalizeHealthBar
local FFlagTopBarSignalizeKeepOutAreas = CoreGuiCommon.Flags.FFlagTopBarSignalizeKeepOutAreas
local FFlagTopBarSignalizeScreenSize = CoreGuiCommon.Flags.FFlagTopBarSignalizeScreenSize

local chrome = parent2.Parent.Chrome
local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled
if Enabled() then local _Service = require(chrome.Service) end

local enabled = Enabled()

local udim = UDim2.new(0, 80, 0, 6)
if enabled then
	udim = UDim2.new(0, 125, 0, 20)
end
local udim_2 = UDim2.new(0, 50, 0, 16)
local udim_3 = UDim2.new(0, 80, 0, 20)
local udim_4 = UDim2.new(0, 220, 0, 16)

local HealthBar = Roact.PureComponent:extend("HealthBar")

HealthBar.validateProps = t.strictInterface({
	layoutOrder = t.optional(t.integer),

	screenSize = if FFlagTopBarSignalizeScreenSize then nil else t.Vector2,
	healthEnabled = if FFlagTopBarSignalizeHealthBar then nil else t.boolean,
	health = if FFlagTopBarSignalizeHealthBar then nil else t.number,
	maxHealth = if FFlagTopBarSignalizeHealthBar then nil else t.number,

	setKeepOutArea = if FFlagTopBarSignalizeKeepOutAreas then nil else t.callback,
	removeKeepOutArea = if FFlagTopBarSignalizeKeepOutAreas then nil else t.callback,
})

local function color3ToVector3(color): Vector3 -- 3 equivalent calls inferred from this helper
	return Vector3.new(color.r, color.g, color.b)
end

local v = {
	[color3ToVector3(Constants.HealthRedColor)] = 0.1, -- inferred equivalent call
	[color3ToVector3(Constants.HealthYellowColor)] = 0.5, -- inferred equivalent call
	[color3ToVector3(Constants.HealthGreenColor)] = 0.8, -- inferred equivalent call
}

local HealthRedColor = Constants.HealthRedColor

local HealthGreenColor = Constants.HealthGreenColor

local function getHealthBarColor(healthRatio)
	if healthRatio <= 0.1 then
		return HealthRedColor
	elseif healthRatio >= 0.8 then
		return HealthGreenColor
	end

	local sum = Vector3.zero
	local sum2 = 0
	for i, v2 in pairs(v) do
		local difference = healthRatio - v2
		if difference == 0 then
			return Color3.new(i.x, i.y, i.z)
		end
		local v3 = 1 / (difference * difference)
		sum += v3 * i
		sum2 += v3
	end

	local vector = sum / sum2
	return Color3.new(vector.x, vector.y, vector.z)
end

function HealthBar:init()
	self.rootRef = Roact.createRef()
	if FFlagTopBarSignalizeHealthBar then
		self.health, self.setHealth = Roact.createBinding(Constants.InitialHealth)
		self.maxHealth, self.setMaxHealth = Roact.createBinding(Constants.InitialHealth)
		self.isDead, self.setIsDead = Roact.createBinding(false)
		self.healthPercent = Roact.joinBindings({ self.health, self.maxHealth, self.isDead }):map(function(list)
			local item = list[1]
			local item2 = list[2]
			local item3 = list[3]

			local clamped = 1
			if item3 then
				clamped = 0
			elseif item2 > 0 then
				clamped = math.clamp(item / item2, 0, 1)
			end

			return clamped
		end)
		self.healthVisible = Roact.joinBindings({ self.health, self.maxHealth }):map(function(list)
			return list[1] < list[2]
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

		local function getHealthEnabled() -- 1 equivalent call inferred from this helper
			return StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Health)
		end

		self.coreGuiChangedSignalConn = StarterGui.CoreGuiChangedSignal:Connect(
			function(coreGuiType, mountHealthBar: boolean)
				if coreGuiType == Enum.CoreGuiType.Health or coreGuiType == Enum.CoreGuiType.All then
					self:setState({ mountHealthBar = mountHealthBar })
				end
			end
		)
		self:setState({ mountHealthBar = getHealthEnabled() }) -- inferred equivalent call
	end
	if FFlagTopBarSignalizeKeepOutAreas then
		self.keepOutAreasStore = CoreGuiCommon.Stores.GetKeepOutAreasStore(false)
	end

	if FFlagTopBarSignalizeScreenSize then
		local getViewportSize = Display.GetDisplayStore(false).getViewportSize
		self.screenSizeBinding, self.setScreenSizeBinding = Roact.createBinding(getViewportSize(false))

		self.disposeScreenSize = Signals.createEffect(function(p)
			self.setScreenSizeBinding(getViewportSize(p))
		end)

		self.healthbarSizeBinding = self.screenSizeBinding:map(function(value)
			if TenFootInterface:IsEnabled() then
				return udim_4
			elseif enabled and value.X <= 320 then
				return udim_2
			elseif enabled and value.X <= 393 then
				return udim_3
			end
			return udim
		end)
	end
end

function HealthBar:onUnmount()
	if FFlagTopBarSignalizeHealthBar then
		self.coreGuiChangedSignalConn:Disconnect()
		self.disposeHealthConnection()
	end
	if FFlagTopBarSignalizeScreenSize then
		self.disposeScreenSize()
	end
end
function HealthBar:renderHealth()
	local v
	if not FFlagTopBarSignalizeHealthBar then
		v = self.props.healthEnabled and self.props.health < self.props.maxHealth
	end

	local healthRatio = 1
	if not FFlagTopBarSignalizeHealthBar then
		if self.props.isDead then
			healthRatio = 0
		elseif self.props.maxHealth > 0 then
			healthRatio = math.clamp(self.props.health / self.props.maxHealth, 0, 1)
		end
	end

	local udim_5
	if not FFlagTopBarSignalizeScreenSize then
		if enabled then
			if self.props.screenSize.X <= 320 then
				udim_5 = udim_2
			elseif self.props.screenSize.X <= 393 then
				udim_5 = udim_3
			else
				udim_5 = udim
			end
		else
			udim_5 = udim
		end
		if TenFootInterface:IsEnabled() then
			udim_5 = udim_4
		end
	end

	local offset = 4
	if TenFootInterface:IsEnabled() then
		offset = 0
	end

	local image, image2, rect

	if enabled then
		image = "rbxasset://textures/ui/TopBar/HealthBarBaseTV.png"
		image2 = "rbxasset://textures/ui/TopBar/HealthBarTV.png"
		rect = Rect.new(8, 8, 9, 9)
	else
		image = "rbxasset://textures/ui/TopBar/HealthBarBase.png"
		image2 = "rbxasset://textures/ui/TopBar/HealthBar.png"
		rect = Rect.new(3, 3, 4, 4)
		if TenFootInterface:IsEnabled() then
			image = "rbxasset://textures/ui/TopBar/HealthBarBaseTV.png"
			image2 = "rbxasset://textures/ui/TopBar/HealthBarTV.png"
			rect = Rect.new(8, 8, 9, 9)
		end
	end

	local function fn(current)
		if not enabled then
			if
				(FFlagTopBarSignalizeHealthBar and self.healthVisible or not FFlagTopBarSignalizeHealthBar and v)
				and current
			then
				if FFlagTopBarSignalizeKeepOutAreas then
					self.keepOutAreasStore.setKeepOutArea(
						Constants.HealthBarKeepOutAreaId,
						current.AbsolutePosition,
						current.AbsoluteSize
					)
				else
					self.props.setKeepOutArea(
						Constants.HealthBarKeepOutAreaId,
						current.AbsolutePosition,
						current.AbsoluteSize
					)
				end
			elseif FFlagTopBarSignalizeKeepOutAreas then
				self.keepOutAreasStore.removeKeepOutArea(Constants.HealthBarKeepOutAreaId)
			else
				self.props.removeKeepOutArea(Constants.HealthBarKeepOutAreaId)
			end
		end
	end
	if self.rootRef.current then
		fn(self.rootRef.current)
	end

	local imageColor
	if FFlagTopBarSignalizeHealthBar then
		imageColor = self.healthPercent:map(getHealthBarColor)
	else
		imageColor = getHealthBarColor(healthRatio)
	end
	return Roact.createElement("Frame", {
		AnchorPoint = if enabled then Vector2.new(1, 0) else nil,
		Position = if enabled then UDim2.new(1, 0, 0, 0) else nil,
		Visible = if FFlagTopBarSignalizeHealthBar then self.healthVisible else v,
		BackgroundTransparency = 1,
		Size = if FFlagTopBarSignalizeScreenSize
			then self.healthbarSizeBinding:map(function(value)
				return UDim2.new(value.X, UDim.new(1, 0))
			end)
			else UDim2.new(udim_5.X, UDim.new(1, 0)),
		LayoutOrder = self.props.layoutOrder,
		[Roact.Change.AbsoluteSize] = fn,
		[Roact.Change.AbsolutePosition] = fn,
		[Roact.Ref] = self.rootRef,
	}, {
		Padding = not Enabled and Roact.createElement("UIPadding", {
			PaddingTop = UDim.new(0, offset),
		}) or nil,

		HealthBar = Roact.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = image,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = rect,
			Size = if FFlagTopBarSignalizeScreenSize then self.healthbarSizeBinding else udim_5,
			Position = UDim2.fromScale(0, 0.5),
			AnchorPoint = Vector2.new(0, 0.5),
		}, {
			Fill = Roact.createElement("ImageLabel", {
				BackgroundTransparency = 1,
				Image = image2,
				ImageColor3 = imageColor,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = rect,
				Size = if FFlagTopBarSignalizeHealthBar
					then self.healthPercent:map(function(xScale)
						return UDim2.fromScale(xScale, 1)
					end)
					else UDim2.fromScale(healthRatio, 1),
			}),
		}),
	})
end

function HealthBar:render()
	if FFlagTopBarSignalizeHealthBar then
		return if self.state.mountHealthBar then self:renderHealth() else nil
	end
	return self:renderHealth()
end

local function mapStateToProps(data)
	return {
		screenSize = if FFlagTopBarSignalizeScreenSize then nil else data.displayOptions.screenSize,
		health = if FFlagTopBarSignalizeHealthBar then nil else data.health.currentHealth,
		maxHealth = if FFlagTopBarSignalizeHealthBar then nil else data.health.maxHealth,
		healthEnabled = if FFlagTopBarSignalizeHealthBar then nil else data.coreGuiEnabled[Enum.CoreGuiType.Health],
	}
end

local function mapDispatchToProps(callback)
	if FFlagTopBarSignalizeKeepOutAreas then
		return {}
	end
	return {
		setKeepOutArea = function(healthBarKeepOutAreaId, absolutePosition, absoluteSize)
			return callback(SetKeepOutArea(healthBarKeepOutAreaId, absolutePosition, absoluteSize))
		end,
		removeKeepOutArea = function(healthBarKeepOutAreaId)
			return callback(RemoveKeepOutArea(healthBarKeepOutAreaId))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(
	mapStateToProps,
	if FFlagTopBarSignalizeKeepOutAreas then nil else mapDispatchToProps
)(HealthBar)