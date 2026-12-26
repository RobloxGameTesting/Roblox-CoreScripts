local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalizationService = game:GetService("LocalizationService")
local StarterGui = game:GetService("StarterGui")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local localPlayer = Players.LocalPlayer
if not localPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	localPlayer = Players.LocalPlayer
end

local Roact = require(CorePackages.Packages.Roact)
local Rodux = require(CorePackages.Packages.Rodux)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Signals = require(CorePackages.Packages.Signals)
local InExperienceTopBar = require(CorePackages.Workspace.Packages.InExperienceTopBar)

local Foundation = require(CorePackages.Packages.Foundation)
local ColorMode = Foundation.Enums.ColorMode

local parent = script.Parent
local parent2 = parent.Parent

local actions = parent.Actions
local components = parent.Components
local reducers = parent.Reducers
local thunks = parent.Thunks
local utility = parent.Utility

local FFlagEnableNewBackpack = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableNewBackpack
local features = if FFlagEnableNewBackpack then require(CorePackages.Workspace.Packages.System).Features else nil
local BackpackScript = if not FFlagEnableNewBackpack then require(parent2.BackpackScript) else nil
local TenFootInterface = require(parent2.TenFootInterface)
local Constants = require(parent2.TopBar.Constants)
local FFlagTopBarSignalizeSetCores = InExperienceTopBar.Flags.FFlagTopBarSignalizeSetCores

local constants = UIBlox.App.Style.Constants
local UiModeStyleProvider = require(CorePackages.Workspace.Packages.Style).UiModeStyleProvider

local CanPlayEmotes = require(utility.CanPlayEmotes)
local Constants2 = require(parent.Constants)

local EmotesMenu = require(components.EmotesMenu)
local EmotesMenuReducer = require(reducers.EmotesMenuReducer)

local OpenMenu = require(thunks.OpenMenu)
local HideMenu = require(actions.HideMenu)

local EmotesChanged = require(actions.EmotesChanged)
local EquippedEmotesChanged = require(actions.EquippedEmotesChanged)
local NumberEmotesLoadedChanged = require(actions.NumberEmotesLoadedChanged)
local SetGuiInset = require(actions.SetGuiInset)
local SetLayout = require(actions.SetLayout)
local SetLocale = require(actions.SetLocale)

local class = {}
class.__index = class

local function isClient(): boolean -- 1 equivalent call inferred from this helper
	return RunService:IsClient() and not RunService:IsEdit() and not RunService:IsRunMode()
end

function class:isOpen()
	return self.store:getState().displayOptions.menuVisible
end

function class:isEmotesLoaded(): boolean
	return self.store:getState().emotesPage.numberEmotesLoaded > 0
end

function class:open()
	self.store:dispatch(OpenMenu())
end

function class:close()
	self.store:dispatch(HideMenu())
end

function class:setTopBarEnabled(topBarEnabled)
	self.topBarEnabled = topBarEnabled

	local coreGuiEnabled = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu)
	if topBarEnabled and coreGuiEnabled and self.canPlayEmotes then
		self:_mount()
	else
		self:_unmount()
	end
end

function class:_connectCoreGuiListeners()
	if FFlagEnableNewBackpack then
		features.onVisibilityChanged(features.FeatureName.Backpack, function(flag)
			if not flag then
				return
			end

			if self:isOpen() then
				self:close()
			end
		end)
	else
		BackpackScript.StateChanged.Event:Connect(function(flag)
			if not flag then
				return
			end

			if self:isOpen() then
				self:close()
			end
		end)
	end
end

function class:_connectApiListeners()
	StarterGui.CoreGuiChangedSignal:connect(function(coreGuiType, flag)
		if not self.topBarEnabled then
			return
		end

		if not self.canPlayEmotes then
			return
		end

		if coreGuiType == Enum.CoreGuiType.EmotesMenu or coreGuiType == Enum.CoreGuiType.All then
			if flag then
				self:_mount()
			else
				self:_unmount()
			end
		end
	end)

	GuiService.EmotesMenuOpenChanged:Connect(function(flag)
		if flag then
			if not self:isOpen() then
				self:open()
			end
		elseif self:isOpen() then
			self:close()
		end
	end)
end

function class:_onEquippedEmotesChanged(p)
	self.store:dispatch(EquippedEmotesChanged(p))
end

function class:_onEmotesChanged(p)
	self.store:dispatch(EmotesChanged(p))
end

function class:_onNumberEmotesLoadedChanged(p)
	self.store:dispatch(NumberEmotesLoadedChanged(p))
	self.EmotesLoaded:Fire(p > 0)
end

function class:_onHumanoidDescriptionChanged(instance)
	if self.equippedEmotesChangedConn then
		self.equippedEmotesChangedConn:Disconnect()
		self.equippedEmotesChangedConn = nil
	end

	if self.emotesChangedConn then
		self.emotesChangedConn:Disconnect()
		self.emotesChangedConn = nil
	end

	if self.numberEmotesLoadedChangedConn then
		self.numberEmotesLoadedChangedConn:Disconnect()
		self.numberEmotesLoadedChangedConn = nil
	end

	if self.humanoidDescriptionAncestryConn then
		self.humanoidDescriptionAncestryConn:Disconnect()
		self.humanoidDescriptionAncestryConn = nil
	end

	if instance then
		self.equippedEmotesChangedConn = instance.EquippedEmotesChanged:Connect(function(p)
			self:_onEquippedEmotesChanged(p)
		end)
		self:_onEquippedEmotesChanged(instance:GetEquippedEmotes())

		self.emotesChangedConn = instance.EmotesChanged:Connect(function(p)
			self:_onEmotesChanged(p)
		end)

		self:_onEmotesChanged(instance:GetEmotes())

		local numberEmotesLoaded = instance:GetPropertyChangedSignal("NumberEmotesLoaded")
		self.numberEmotesLoadedChangedConn = numberEmotesLoaded:Connect(function(_)
			self:_onNumberEmotesLoadedChanged(instance.NumberEmotesLoaded)
		end)
		self:_onNumberEmotesLoadedChanged(instance.NumberEmotesLoaded)

		self.humanoidDescriptionAncestryConn = instance.AncestryChanged:Connect(function(p, parent)
			if p == instance and parent == nil then
				self:_onHumanoidDescriptionChanged(nil)
			end
		end)
	else
		self:_onEquippedEmotesChanged({})
		self:_onEmotesChanged({})
		self:_onNumberEmotesLoadedChanged(-1)
	end
end

function class:_onHumanoidChanged(humanoid)
	if self.humanoidChildAddedConn then
		self.humanoidChildAddedConn:Disconnect()
		self.humanoidChildAddedConn = nil
	end

	if self.humanoidAncestryChangedConn then
		self.humanoidAncestryChangedConn:Disconnect()
		self.humanoidAncestryChangedConn = nil
	end

	if humanoid then
		self.humanoidChildAddedConn = humanoid.ChildAdded:Connect(function(humanoidDescription)
			if humanoidDescription:IsA("HumanoidDescription") then
				self:_onHumanoidDescriptionChanged(humanoidDescription)
			end
		end)

		local humanoidDescription = humanoid:FindFirstChildOfClass("HumanoidDescription")
		if humanoidDescription then
			self:_onHumanoidDescriptionChanged(humanoidDescription)
		end

		self.humanoidAncestryChangedConn = humanoid.AncestryChanged:Connect(function(p, parent)
			if p == humanoid and parent == nil then
				self:_onHumanoidChanged(nil)
			end
		end)
	else
		self:_onHumanoidDescriptionChanged(nil)
	end
end

function class:_onCharacterAdded(character)
	if self.characterChildAddedConn then
		self.characterChildAddedConn:Disconnect()
		self.characterChildAddedConn = nil
	end

	self.characterChildAddedConn = character.ChildAdded:Connect(function(humanoid)
		if humanoid:IsA("Humanoid") then
			self:_onHumanoidChanged(humanoid)
		end
	end)

	local humanoid = character:FindFirstChildWhichIsA("Humanoid")
	if humanoid then
		self:_onHumanoidChanged(humanoid)
	end
end

function class:_connectListeners()
	self:_connectCoreGuiListeners()
	self:_connectApiListeners()

	localPlayer.CharacterAdded:Connect(function(character)
		self:_onCharacterAdded(character)
	end)

	if localPlayer.Character then
		self:_onCharacterAdded(localPlayer.Character)
	end

	LocalizationService:GetPropertyChangedSignal("RobloxLocaleId"):Connect(function()
		self.store:dispatch(SetLocale(LocalizationService.RobloxLocaleId))
	end)

	CanPlayEmotes.ChangedEvent.Event:connect(function(canPlayEmotes)
		self.canPlayEmotes = canPlayEmotes
		local coreGuiEnabled = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu)

		if canPlayEmotes and self.topBarEnabled and coreGuiEnabled then
			self:_mount()
		else
			self:_unmount()
		end
	end)

	if FFlagTopBarSignalizeSetCores then
		self.disposeEffect = Signals.createEffect(function(p)
			local getTopBarStore = InExperienceTopBar.Stores.GetTopBarStore
			if getTopBarStore then
				self:setTopBarEnabled(getTopBarStore(p).getTopBarCoreGuiEnabled(p))
			end
		end)
	end
end

function class:_onStateChanged(p, p2)
	if p2.displayOptions.menuVisible ~= p.displayOptions.menuVisible then
		self.EmotesMenuToggled:Fire(p.displayOptions.menuVisible)

		GuiService:SetEmotesMenuOpen(p.displayOptions.menuVisible)
	end
end

function class:_mount()
	local style = {
		themeName = ColorMode.Dark,
		fontName = constants.FontName.Gotham,
	}

	if not self.instance then
		local children = Roact.createElement(RoactRodux.StoreProvider, { store = self.store }, {
			StyleProvider = Roact.createElement(UiModeStyleProvider, { style = style }, {
				EmotesMenu = Roact.createElement(EmotesMenu),
			}),
		})

		local element = Roact.createElement(
			"Folder",
			{ Name = "EmotesMenu" },
			children
		)

		self.instance = Roact.mount(element, RobloxGui, "EmotesMenu")

		self.MenuIsVisible = true
		self.MenuVisibilityChanged:Fire(true)
	end
end

function class:_unmount()
	if self.instance then
		Roact.unmount(self.instance)
		self.instance = nil

		self.MenuIsVisible = false
		self.MenuVisibilityChanged:Fire(false)
	end
end

function class.new()
	local self = setmetatable({}, class)

	self.canPlayEmotes = CanPlayEmotes.Value
	self.topBarEnabled = true

	self.EmotesMenuToggled = Instance.new("BindableEvent")

	self.MenuIsVisible = false

	self.MenuVisibilityChanged = Instance.new("BindableEvent")

	self.EmotesLoaded = Instance.new("BindableEvent")

	self.store = Rodux.Store.new(EmotesMenuReducer, {}, { Rodux.thunkMiddleware })

	if not isClient() then -- inferred equivalent call
		return self
	end

	self.store.changed:connect(function(a, b)
		self:_onStateChanged(a, b)
	end)

	self.store:dispatch(SetLocale(LocalizationService.RobloxLocaleId))

	if TenFootInterface:IsEnabled() then
		self.store:dispatch(SetLayout(Constants2.Layout.TenFoot))
	end

	local result = Constants.ApplyDisplayScale(Constants.TopBarHeight)
	if not RobloxGui.IgnoreGuiInset then
		self.store:dispatch(SetGuiInset(result))
	end

	self:_mount()

	self:_connectListeners()

	return self
end

return class.new()