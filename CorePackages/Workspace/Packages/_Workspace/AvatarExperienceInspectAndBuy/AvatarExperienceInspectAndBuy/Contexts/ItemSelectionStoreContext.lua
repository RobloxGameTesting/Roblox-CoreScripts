local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local createItemSelectionStore = require(AvatarExperienceInspectAndBuy.Stores.createItemSelectionStore)

local context = React.createContext(nil)

local function ItemSelectionStoreProvider(props)
	local itemSelectionStore = React.useMemo(function()
		return createItemSelectionStore()
	end, {})

	return React.createElement(context.Provider, { value = itemSelectionStore }, props.children)
end

local function useItemSelectionStore()
	local context2 = React.useContext(context)
	if not context2 then
		error("useItemSelectionStore must be used within an ItemSelectionStoreProvider")
	end
	return context2
end

return {
	Provider = ItemSelectionStoreProvider,
	useItemSelectionStore = useItemSelectionStore,
}