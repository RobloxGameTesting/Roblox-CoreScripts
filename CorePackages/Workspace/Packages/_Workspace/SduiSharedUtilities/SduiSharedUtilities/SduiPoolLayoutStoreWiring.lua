local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local CollectionViews = require(parent.CollectionViews)
local SduiPoolStore = require(parent.SduiCoreSystem).SduiPoolStore

local function SduiPoolLayoutStoreWiring(p)
	local collectionLayoutStore = React.useContext(CollectionViews.CollectionLayoutStoreContext)
	React.useEffect(function()
		if collectionLayoutStore == nil then
			return
		end
		local sduiPoolStore = SduiPoolStore.getSduiPoolStore(p.configKey)
		sduiPoolStore.setLayoutStore(collectionLayoutStore)
		return function()
			sduiPoolStore.setLayoutStore(nil)
		end
	end, { p.configKey, collectionLayoutStore })
	return nil
end

return SduiPoolLayoutStoreWiring