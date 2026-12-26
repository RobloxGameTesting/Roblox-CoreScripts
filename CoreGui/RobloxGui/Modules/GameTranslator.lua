local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")

local translator
local LocalPlayer
local LocaleId
local localeIdChangedConnection
local bindableEvent = Instance.new("BindableEvent")

local function handlePlayerOrLocaleChanged() -- 1 equivalent call inferred from this helper
	if LocalPlayer and LocalPlayer.LocaleId ~= LocaleId then
		LocaleId = LocalPlayer.LocaleId
		bindableEvent:Fire(LocaleId)
	end
end

local function reset() -- 1 equivalent call inferred from this helper
	translator = nil
	LocalPlayer = nil

	if localeIdChangedConnection then
		localeIdChangedConnection:Disconnect()
		localeIdChangedConnection = nil
	end
end

local function getTranslator() -- 2 equivalent calls inferred from this helper
	if not translator then
		LocalPlayer = Players.LocalPlayer
		if LocalPlayer then
			translator = LocalizationService:GetTranslatorForPlayer(LocalPlayer)
			handlePlayerOrLocaleChanged() -- inferred equivalent call

			localeIdChangedConnection = LocalPlayer:GetPropertyChangedSignal("LocaleId")
				:Connect(handlePlayerOrLocaleChanged)
		end
	end
	return translator
end

local registryInfos = {}

local function unregisterGui(descendant) -- 1 equivalent call inferred from this helper
	local registryInfo = registryInfos[descendant]
	if not registryInfo then
		return
	end
	registryInfo.connection:Disconnect()
	registryInfos[descendant] = nil
end

local function makeAncestryChangedHandler(descendant, registryInfo) -- 1 equivalent call inferred from this helper
	return function(_, _)
		if game:IsAncestorOf(descendant) then
			registryInfo.hasBeenAdded = true
		elseif registryInfo.hasBeenAdded then
			unregisterGui(descendant) -- inferred equivalent call
		end
	end
end

local function updateRegistryInfo(registryInfo, context, text) -- 2 equivalent calls inferred from this helper
	registryInfo.context = context
	registryInfo.text = text
end

local function makeRegistryInfo(descendant, context, text)
	local registryInfo = { hasBeenAdded = game:IsAncestorOf(descendant) }
	updateRegistryInfo(registryInfo, context, text) -- inferred equivalent call
	registryInfo.connection = descendant.AncestryChanged:Connect(makeAncestryChangedHandler(descendant, registryInfo)) -- inferred equivalent call

	return registryInfo
end

local function registerGui(guiObject, context, text) -- 1 equivalent call inferred from this helper
	if registryInfos[guiObject] == nil then
		registryInfos[guiObject] = makeRegistryInfo(guiObject, context, text)
	else
		updateRegistryInfo(registryInfos[guiObject], context, text) -- inferred equivalent call
	end
end

Players:GetPropertyChangedSignal("LocalPlayer"):Connect(function()
	reset() -- inferred equivalent call
	getTranslator() -- inferred equivalent call
end)

local GameTranslator = {}

GameTranslator.LocaleChanged = bindableEvent.Event

function GameTranslator:TranslateGameText(p, p2)
	local translator = getTranslator() -- inferred equivalent call
	if translator then
		return translator:RobloxOnlyTranslate(p, p2)
	end
	return p2
end

local function retranslateAll()
	for guiObject, registryInfo in pairs(registryInfos) do
		guiObject.Text = GameTranslator:TranslateGameText(registryInfo.context, registryInfo.text)
	end
end

LocalizationService.AutoTranslateWillRun:Connect(retranslateAll)

function GameTranslator:TranslateAndRegister(guiObject, context, text)
	guiObject.Text = self:TranslateGameText(context, text)
	registerGui(guiObject, context, text) -- inferred equivalent call
	return text
end

return GameTranslator