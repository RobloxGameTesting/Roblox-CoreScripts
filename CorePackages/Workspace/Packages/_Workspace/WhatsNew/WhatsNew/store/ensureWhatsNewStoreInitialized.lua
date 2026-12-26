local WhatsNew = script:FindFirstAncestor("WhatsNew")

local Types = require(WhatsNew.Types)
local GetWhatsNewStore = require(WhatsNew.store.GetWhatsNewStore)
local LoadWhatsNewRegistry = require(WhatsNew.registry.LoadWhatsNewRegistry)
local ScopeActions = require(WhatsNew.registry.ScopeActions)
local createResolveDeps = require(WhatsNew.storage.createResolveDeps)

local debounce = false

local function ensureWhatsNewStoreInitialized(p)
	if debounce then
		return
	end

	local deps = p.deps or createResolveDeps.createResolveDeps()

	local rootTourMap = LoadWhatsNewRegistry.loadBundledRegistry(deps, {
		scopeActions = p.scopeActions,
	})

	GetWhatsNewStore().initialize({
		rootTourMap = rootTourMap,
		scopeActions = p.scopeActions,
	})

	debounce = true
end

local function resetForTests()
	debounce = false
	GetWhatsNewStore().resetForTests()
end

return {
	ensureWhatsNewStoreInitialized = ensureWhatsNewStoreInitialized,
	resetForTests = resetForTests,
}