local ChromeShared = script:FindFirstAncestor("ChromeShared")
local ChromeUtils = require(ChromeShared.Service.ChromeUtils)

local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local LocalizationService = game:GetService("LocalizationService")
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local localization = Localization.new(LocalizationService.RobloxLocaleId)

local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)

local Chrome = require(CorePackages.Workspace.Packages.Chrome)

local Signal = AppCommonLib.Signal
local AvailabilitySignal = ChromeUtils.AvailabilitySignal
local AvailabilitySignalState = ChromeUtils.AvailabilitySignalState

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagGamepadIconSupportCheck = SharedFlags.FFlagGamepadIconSupportCheck

local ShortcutService = ({})
ShortcutService.__index = ShortcutService

local function _handleShortcutEvent(object) -- 1 equivalent call inferred from this helper
	return function(actionName: string, userInputState, _)
		if userInputState ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Pass
		end

		for k, shortcut in object._shortcuts do
			if shortcut.actionName and shortcut.actionName == actionName then
				return object:activateShortcut(k) or Enum.ContextActionResult.Sink
			end
		end
		return Enum.ContextActionResult.Pass
	end
end

function ShortcutService.new()
	local self = {}

	self._shortcuts = {}
	self._shortcutBarList = {}
	self._shortcutBarHiddenOverrides = {}

	self.onShortcutBarChanged = Signal.new()

	self._boundShortcuts = {}

	return setmetatable(self, ShortcutService)
end

function ShortcutService:registerShortcut(shortcut)
	if self._shortcuts[shortcut.id] then
		warn(string.format("shortcut " .. shortcut.id .. " already registered", debug.traceback()))
	end

	if shortcut.label then
		shortcut.label = localization:Format(shortcut.label)
	end
	shortcut.displayPriority = shortcut.displayPriority or 0
	if shortcut.availability == nil then
		shortcut.availability = AvailabilitySignal.new(AvailabilitySignalState.Available)
	end

	shortcut.availability:connect(function()
		self:shortcutChanged(shortcut)
	end)

	shortcut.icon = UserInputService:GetImageForKeyCode(shortcut.keyCode)

	self._shortcuts[shortcut.id] = shortcut
end

function ShortcutService:activateShortcut(key)
	if self._shortcuts[key] then
		local shortcut = self._shortcuts[key]

		if shortcut.activated then
			return shortcut.activated()
		end
	end
	return nil
end

function ShortcutService:shortcutChanged(_)
	self:updateShortcutBar(self:getCurrentShortcutBar())
end

function ShortcutService:updateShortcutBar(currentShortcutBar)
	self:_unbindAllShortcuts()
	self._currentShortcutBar = currentShortcutBar

	if self._shortcutBarHidden then
		self.onShortcutBarChanged:fire(nil)
	else
		self.onShortcutBarChanged:fire(currentShortcutBar)

		if currentShortcutBar and self._shortcutBarList[currentShortcutBar] then
			self:_bindShortcutBar(currentShortcutBar)
		end
	end
end

function ShortcutService:configureShortcutBar(key, p)
	self._shortcutBarList[key] = p
end

function ShortcutService:setShortcutBar(currentShortcutBar)
	if self._currentShortcutBar ~= currentShortcutBar then
		self:updateShortcutBar(currentShortcutBar)
	end
end

function ShortcutService:setHideShortcutBar(key, shortcutBarHiddenOverride: boolean?)
	if self._shortcutBarHiddenOverrides[key] ~= shortcutBarHiddenOverride then
		if shortcutBarHiddenOverride then
			self._shortcutBarHiddenOverrides[key] = shortcutBarHiddenOverride
		else
			self._shortcutBarHiddenOverrides[key] = nil
		end

		local shortcutBarHidden = false
		for _, shortcutBarHiddenOverride2 in pairs(self._shortcutBarHiddenOverrides) do
			if shortcutBarHiddenOverride2 then
				shortcutBarHidden = true
				break
			end
		end

		self._shortcutBarHidden = shortcutBarHidden
		self:updateShortcutBar(self._currentShortcutBar)
	end
end

function ShortcutService:getHideShortcutBar()
	return self._shortcutBarHidden
end

function ShortcutService:getShortcut(key)
	return self._shortcuts[key]
end

function ShortcutService:getShortcutsFromBar(key, _)
	if not key then
		return {}
	end
	local shortcuts = {}

	for _, v in self._shortcutBarList[key] do
		if self._shortcuts[v] then
			local shortcut = self._shortcuts[v]

			if
				shortcut.availability:get() ~= AvailabilitySignalState.Unavailable
				and (
					not FFlagGamepadIconSupportCheck
					or UserInputService:GamepadSupports(UserInputService:GetLastInputType(), shortcut.keyCode)
				)
			then
				table.insert(shortcuts, shortcut)
			end
		else
			warn(string.format("shortcut " .. v .. " not found", debug.traceback()))
		end
	end

	return shortcuts
end

function ShortcutService:getCurrentShortcutBar()
	return self._currentShortcutBar
end

function ShortcutService:_bindShortcutBar(currentShortcutBar)
	for _, v in self._shortcutBarList[currentShortcutBar] do
		local shortcut = self._shortcuts[v]
		if not shortcut or not shortcut.actionName then
			continue
		end
		self:_unbindShortcut(v)
		if shortcut.availability:get() ~= AvailabilitySignalState.Unavailable then
			self:_bindShortcut(v)
		end
	end
end

function ShortcutService:_unbindShortcutBar(key)
	if key then
		for _, v in self._shortcutBarList[key] do
			local shortcut = self._shortcuts[v]
			if shortcut and shortcut.actionName then
				self:_unbindShortcut(v)
			end
		end
	end
end

function ShortcutService:_bindShortcut(key)
	local shortcut = self._shortcuts[key]
	if shortcut and shortcut.actionName then
		ContextActionService:BindCoreAction(shortcut.actionName, _handleShortcutEvent(self), false, shortcut.keyCode) -- inferred equivalent call
		self._boundShortcuts[shortcut.actionName] = true
	end
end

function ShortcutService:_unbindShortcut(key)
	local shortcut = self._shortcuts[key]
	if shortcut and shortcut.actionName then
		ContextActionService:UnbindCoreAction(shortcut.actionName)
		self._boundShortcuts[shortcut.actionName] = false
	end
end

function ShortcutService:_unbindAllShortcuts()
	for k, boundShortcut in self._boundShortcuts do
		if boundShortcut then
			ContextActionService:UnbindCoreAction(k)
			self._boundShortcuts[k] = false
		end
	end
end

return ShortcutService