local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local Signals = require(parent.Signals)
local Types = require(ChatUIPrimitives.UniversalMessage.Types)

local createSignal = Signals.createSignal

local list = {}

local function notifySettingsChangedForTesting()
	local clone = table.clone(list)
	for _, fn in clone do
		fn()
	end
end

local function createExpressionCatalogResource(callback)
	local gameSettings = UserSettings().GameSettings

	local signal, fn = createSignal(nil)

	local count = 0
	local connections = {}

	local count2 = 0

	local function refresh() -- 1 equivalent call inferred from this helper
		count2 += 1
		local thisCount = count2
		task.spawn(function()
			local success, result = pcall(callback)
			if thisCount ~= count2 or not success then
				return
			end
			fn(result)
		end)
	end

	local function acquire()
		count += 1
		if count > 1 then
			return
		end
		refresh() -- inferred equivalent call
		table.insert(list, refresh)
		table.insert(connections, gameSettings:GetPropertyChangedSignal("ChatTranslationLocale"):Connect(refresh))
		table.insert(connections, gameSettings:GetPropertyChangedSignal("ChatTranslationEnabled"):Connect(refresh))
	end

	local function release()
		if count == 0 then
			return
		end
		count -= 1
		if count > 0 then
			return
		end
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		local index = table.find(list, refresh)
		if index ~= nil then
			table.remove(list, index)
		end
		count2 += 1
	end

	return {
		getCatalog = signal,
		acquire = acquire,
		release = release,
	}
end

return setmetatable({ _notifySettingsChangedForTesting = notifySettingsChangedForTesting }, {
	__call = function(self, callback)
		return createExpressionCatalogResource(callback)
	end,
})