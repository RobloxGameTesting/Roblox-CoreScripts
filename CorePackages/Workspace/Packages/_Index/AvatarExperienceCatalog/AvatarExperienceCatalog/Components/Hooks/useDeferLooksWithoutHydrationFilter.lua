local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)

local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FIntAXLookImpressionDeferTimeoutMs = AvatarExperienceFlags.FIntAXLookImpressionDeferTimeoutMs

local RoactUtils = require(parent.RoactUtils)
local useStore = RoactUtils.Hooks.RoactRodux.useStore

local WidgetListInfoViewModel = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListInfoViewModel)
local selectHydratedLookType = require(AvatarExperienceCatalog.State.Selectors.selectHydratedLookType)

local function useDeferLooksWithoutHydrationFilter(p)
	local store = useStore()
	local content = if p then p.content else nil

	local ref = React.useRef(false)

	React.useEffect(function()
		ref.current = false

		local duration = math.max(0, FIntAXLookImpressionDeferTimeoutMs) / 1000
		local thread = task.delay(duration, function()
			ref.current = true
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	return React.useCallback(function(key: number): boolean
		if ref.current then
			return true
		end

		local v = content and content[key] or nil
		if v == nil then
			return true
		end

		if v.type ~= ItemTypeEnum.Look then
			return true
		end

		local id = v.id
		if id == nil then
			return true
		end

		local hydratedLookType = selectHydratedLookType(store:getState(), tostring(id))
		return hydratedLookType ~= nil
	end, { content, store })
end

return useDeferLooksWithoutHydrationFilter