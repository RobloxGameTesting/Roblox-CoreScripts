local WhatsNew = script:FindFirstAncestor("WhatsNew")
local parent = WhatsNew.Parent

local FFlagWhatsNewCompleteOnOpenAction = require(WhatsNew.Flags.FFlagWhatsNewCompleteOnOpenAction)
local Signals = require(parent.Signals)
local Types = require(WhatsNew.Types)

local function assertValidKey(kind: string) -- 4 equivalent calls inferred from this helper
	assert(kind ~= "", "scope action key must be a non-empty string")
end

local function createScopeActions(actions)
	local config = {
		_actions = {},
		_openStateBindings = {},
		_openStateDisposers = {},
	}

	if actions ~= nil then
		for k, action in actions do
			assertValidKey(k) -- inferred equivalent call
			config._actions[k] = action
		end
	end

	local scopeActions = {}

	function scopeActions:register(key: string, action)
		assertValidKey(key) -- inferred equivalent call
		assert(config._actions[key] == nil, `scope action already registered: {key}`)
		config._actions[key] = action
	end

	function scopeActions:has(key: string): boolean
		return config._actions[key] ~= nil
	end

	function scopeActions:invoke(key: string)
		local action = config._actions[key]
		assert(action ~= nil, `unknown scope action key: {key}`)
		action()
	end

	function scopeActions:getRegisteredKeys()
		local registeredKeys = {}
		for registeredKey in config._actions do
			table.insert(registeredKeys, registeredKey)
		end
		table.sort(registeredKeys)
		return registeredKeys
	end

	function scopeActions:toMap()
		return table.clone(config._actions)
	end

	function scopeActions:bindOpenState(openStateBinding)
		assertValidKey(openStateBinding.openActionKey) -- inferred equivalent call
		assertValidKey(openStateBinding.closeActionKey) -- inferred equivalent call
		assert(openStateBinding.getIsOpen ~= nil, "bindOpenState requires getIsOpen")
		assert(
			config._actions[openStateBinding.openActionKey] ~= nil,
			`bindOpenState openActionKey not registered: {openStateBinding.openActionKey}`
		)

		assert(
			config._actions[openStateBinding.closeActionKey] ~= nil,
			`bindOpenState closeActionKey not registered: {openStateBinding.closeActionKey}`
		)

		for _, openStateBinding2 in config._openStateBindings do
			assert(
				openStateBinding2.openActionKey ~= openStateBinding.openActionKey,
				`open state already bound for openActionKey: {openStateBinding.openActionKey}`
			)

			assert(
				openStateBinding2.closeActionKey ~= openStateBinding.closeActionKey,
				`open state already bound for closeActionKey: {openStateBinding.closeActionKey}`
			)
		end

		table.insert(config._openStateBindings, openStateBinding)
	end

	function scopeActions:stopOpenStateWiring()
		for _, openStateDisposer in config._openStateDisposers do
			openStateDisposer()
		end
		table.clear(config._openStateDisposers)
	end

	function scopeActions:startOpenStateWiring(data)
		scopeActions:stopOpenStateWiring()

		for _, openStateBinding in config._openStateBindings do
			local effect = Signals.createEffect(function(p)
				local isOpen = openStateBinding.getIsOpen(p)

				data.getRuntimeStateSignal(p)
				if isOpen then
					data.notifyScopeOpened(openStateBinding.openActionKey)
				else
					data.notifyScopeClosed(openStateBinding.closeActionKey)
				end
			end)
			table.insert(config._openStateDisposers, effect)
		end
	end

	return scopeActions
end

local function collectRegistryActionKeys(data)
	local actionKeySet = {}
	local actionKeys = {}

	local function addKey(actionKey: string?) -- 4 equivalent calls inferred from this helper
		if actionKey == nil or actionKey == "" or actionKeySet[actionKey] then
			return
		end
		actionKeySet[actionKey] = true
		table.insert(actionKeys, actionKey)
	end

	for _, scopeTour in data.scopeTours do
		addKey(scopeTour.openActionKey) -- inferred equivalent call
		addKey(scopeTour.closeActionKey) -- inferred equivalent call
	end

	if FFlagWhatsNewCompleteOnOpenAction then
		for _, v in data.whatsNew do
			addKey(v.completeOnOpenActionKey) -- inferred equivalent call
		end

		for _, v in data.onboarding do
			addKey(v.completeOnOpenActionKey) -- inferred equivalent call
		end
	end

	table.sort(actionKeys)
	return actionKeys
end

return {
	createScopeActions = createScopeActions,
	collectRegistryActionKeys = collectRegistryActionKeys,
}