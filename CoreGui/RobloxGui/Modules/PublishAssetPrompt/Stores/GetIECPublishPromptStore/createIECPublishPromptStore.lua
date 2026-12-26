local CorePackages = game:GetService("CorePackages")
local Signals = require(CorePackages.Packages.Signals)
local SignalsExperimental = require(CorePackages.Packages.SignalsExperimental)

local parent = script.Parent.Parent.Parent
local PromptType = require(parent.PromptType)

local function createIECPublishPromptStore()
	local list = {}
	local signal, fn = Signals.createSignal(nil)
	local signal2, fn2 = Signals.createSignal(nil)
	local signal3, fn3 = Signals.createSignal(nil)
	local signal4, fn4 = Signals.createSignal(nil)
	local signal5, fn5 = Signals.createSignal(nil)
	local signal6, fn6 = Signals.createSignal(nil)
	local signal7, fn7 = Signals.createSignal(nil)
	local signal8, fn8 = Signals.createSignal(nil)
	local signal9, fn9 = Signals.createSignal(nil)
	local signal10, fn10 = Signals.createSignal(nil)
	local signal11, fn11 = Signals.createSignal(nil)
	local signal12, fn12 = Signals.createSignal(nil)

	local signal13, fn13 = Signals.createSignal(nil)

	local function setPromptInfo(data)
		fn(data.promptType)
		fn2(data.guid)
		fn3(data.scopes)
		fn4(data.assetInstance)
		fn5(data.assetType)
		fn6(data.accessoryType)
		fn7(data.makeupEntries)
		fn8(data.humanoidModel)
		fn9(data.accessoryInstance)
		fn10(data.priceInRobux)
		fn11(data.errorMessage)
		fn12(data.promptVisible)
	end

	local function openPrompt(data) -- 4 equivalent calls inferred from this helper
		if signal(false) then
			table.insert(list, data)
		else
			SignalsExperimental.batch(function()
				setPromptInfo(data)
			end)
		end
	end

	local function openPublishAssetPrompt(accessory, assetType, guid: string, scopes)
		if accessory:IsA("Accessory") then
			local model = Instance.new("Model")
			model.Parent = accessory.Parent
			accessory.Parent = model
			local basePart = accessory:FindFirstChildWhichIsA("BasePart", true)
			if basePart == nil then
				print("Error: accessory to be published does not contain a BasePart")
			else
				model.PrimaryPart = basePart
				accessory = model
			end
		end

		openPrompt({ -- inferred equivalent call
			promptType = PromptType.PublishAssetSingleStep,
			assetInstance = accessory,
			assetType = assetType,
			guid = guid,
			scopes = scopes,
		})
	end

	local function openPublishAvatarPrompt(guid: string, scopes)
		openPrompt({ -- inferred equivalent call
			promptType = PromptType.PublishAvatar,
			guid = guid,
			scopes = scopes,
		})
	end

	local function openPublishAvatarAssetPrompt(accessoryType, guid: string, scopes)
		openPrompt({ -- inferred equivalent call
			promptType = PromptType.PublishAvatarAsset,
			accessoryType = accessoryType,
			guid = guid,
			scopes = scopes,
		})
	end

	local function openPublishMakeupLookPrompt(guid: string, scopes, makeupEntries)
		openPrompt({ -- inferred equivalent call
			promptType = PromptType.PublishMakeupLook,
			guid = guid,
			scopes = scopes,
			makeupEntries = makeupEntries,
		})
	end

	local function closeOpenPrompt()
		SignalsExperimental.batch(function()
			if #list == 0 then
				setPromptInfo({})
				fn13(nil)
			else
				setPromptInfo(table.remove(list, 1))
			end
		end)
	end

	local function reset()
		SignalsExperimental.batch(function()
			table.clear(list)
			setPromptInfo({})
			fn13(nil)
		end)
	end

	return {
		getPromptType = signal,
		getGuid = signal2,
		getScopes = signal3,
		getAssetInstance = signal4,
		getAssetType = signal5,
		getAccessoryType = signal6,
		getMakeupEntries = signal7,
		getHumanoidModel = signal8,
		getAccessoryInstance = signal9,
		getPriceInRobux = signal10,
		getErrorMessage = signal11,
		getPromptVisible = signal12,
		getResultModalType = signal13,
		openPublishAssetPrompt = openPublishAssetPrompt,
		openPublishAvatarPrompt = openPublishAvatarPrompt,
		openPublishAvatarAssetPrompt = openPublishAvatarAssetPrompt,
		openPublishMakeupLookPrompt = openPublishMakeupLookPrompt,
		closeOpenPrompt = closeOpenPrompt,
		reset = reset,
		openResultModal = function(p)
			if p ~= nil then
				fn13(p)
			end
		end,
		closeResultModal = function()
			fn13(nil)
		end,
		setHumanoidModel = function(humanoidModel)
			if humanoidModel ~= nil then
				fn8(humanoidModel)
			end
		end,
		setAccessoryInstance = function(accessoryInstance)
			if accessoryInstance ~= nil then
				fn9(accessoryInstance)
			end
		end,
		setPriceInRobux = function(priceInRobux: number?)
			if priceInRobux ~= nil then
				fn10(priceInRobux)
			end
		end,
		setPromptVisibility = function(promptVisibility: boolean?)
			if promptVisibility ~= nil then
				fn12(promptVisibility)
			end
		end,
		openValidationErrorModal = function(p: string?)
			if p ~= nil then
				fn11(p)
			end
		end,
	}
end

return createIECPublishPromptStore