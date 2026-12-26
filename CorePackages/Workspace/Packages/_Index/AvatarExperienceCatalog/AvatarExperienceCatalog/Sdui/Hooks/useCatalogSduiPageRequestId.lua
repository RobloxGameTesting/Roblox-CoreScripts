local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local CatalogSduiPageContext = require(AvatarExperienceCatalog.Sdui.CatalogSduiPageContext)
local GetCatalogPageRequestIdStore = require(AvatarExperienceCatalog.Stores.GetCatalogPageRequestIdStore)

local function useCatalogSduiPageRequestId()
	local catalogSduiPage = React.useContext(CatalogSduiPageContext)
	local identifier = if catalogSduiPage then catalogSduiPage.identifier else nil
	local catalogPageRequestIdStore = GetCatalogPageRequestIdStore(false)
	local entry = useSignalState(catalogPageRequestIdStore.getPageRequestIdMap)[identifier or ""]

	React.useEffect(function()
		if identifier ~= nil then
			catalogPageRequestIdStore.getOrCreatePageRequestId(identifier)
		end
	end, { identifier, catalogPageRequestIdStore })

	return identifier, entry
end

return useCatalogSduiPageRequestId