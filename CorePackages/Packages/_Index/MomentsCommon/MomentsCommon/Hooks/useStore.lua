local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)
local RoactRodux = require(parent.RoactRodux)

local StoreContext = RoactRodux.StoreContext

local function useStore()
	local store = React.useContext(StoreContext)
	assert(store, "useDispatch and useSelector can only be called from a descendant of the Rodux Store Provider")
	return store
end

return useStore