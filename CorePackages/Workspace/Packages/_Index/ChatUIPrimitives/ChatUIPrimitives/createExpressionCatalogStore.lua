local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local Signals = require(parent.Signals)
local FFlagExpChatUseExpressionCatalogNormalizer = require(ChatUIPrimitives.Flags.FFlagExpChatUseExpressionCatalogNormalizer)
local normalizeExpressionCatalog = require(ChatUIPrimitives.PresetChat.normalizeExpressionCatalog)
local normalizePresetCatalog = require(ChatUIPrimitives.PresetChat.normalizePresetCatalog)
local presetCatalogToExpressionCatalog = require(ChatUIPrimitives.PresetChat.presetCatalogToExpressionCatalog)
local Types = require(ChatUIPrimitives.UniversalMessage.Types)

local createSignal = Signals.createSignal

local function createExpressionCatalogStore(callback)
	local gameSettings = UserSettings().GameSettings

	local signal, fn = createSignal("disabled")

	local signal2, fn2 = createSignal({})
	local signal3, fn3 = createSignal(false)

	local count = 0
	local connections = {}

	local count2 = 0

	local function refresh() -- 1 equivalent call inferred from this helper
		count2 += 1
		local thisCount = count2
		fn3(true)
		task.spawn(function()
			local result = callback()
			if thisCount ~= count2 then
				return
			end
			fn3(false)
			if FFlagExpChatUseExpressionCatalogNormalizer then
				local expressionCatalog = if result ~= nil then normalizeExpressionCatalog(result) else nil
				if expressionCatalog == nil then
					return
				end
				fn(expressionCatalog.status)
				fn2(expressionCatalog.categoryGroups)
			else
				local presetCatalog = if result ~= nil then normalizePresetCatalog(result) else nil
				if presetCatalog == nil then
					return
				end
				local result2 = presetCatalogToExpressionCatalog(presetCatalog)
				fn(result2.status)
				fn2(result2.categoryGroups)
			end
		end)
	end

	local function acquire()
		count += 1
		if count == 1 then
			refresh() -- inferred equivalent call
			table.insert(
				connections,
				gameSettings:GetPropertyChangedSignal("ChatTranslationLocale"):Connect(refresh)
			)

			table.insert(
				connections,
				gameSettings:GetPropertyChangedSignal("ChatTranslationEnabled"):Connect(refresh)
			)
		end
	end

	local function release()
		count -= 1
		if count <= 0 then
			count = 0
			for _, connection in connections do
				connection:Disconnect()
			end
			table.clear(connections)

			count2 += 1

			fn3(false)
		end
	end

	local function _resetForTesting()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		count = 0
		count2 += 1
		fn("disabled")
		fn2({})
		fn3(false)
	end

	return {
		getStatus = signal,
		getCategoryGroups = signal2,
		getIsLoading = signal3,
		acquire = acquire,
		release = release,
		_resetForTesting = _resetForTesting,
	}
end

return createExpressionCatalogStore