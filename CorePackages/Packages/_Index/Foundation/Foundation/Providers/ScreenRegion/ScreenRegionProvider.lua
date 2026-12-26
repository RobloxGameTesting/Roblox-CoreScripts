local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local ScreenRegion = require(script.Parent.ScreenRegion)
local ScreenRegionKind = require(script.Parent.ScreenRegionKind)
local regionPolicies = require(script.Parent.regionPolicies)
local resolveRegion = require(script.Parent.resolveRegion)

local context = React.createContext(nil)

local function createManager(regionPolicies)
	local dict = {}
	local claimedAt = 0

	local function recompute(key)
		local entry = dict[key]
		local regionPolicy = regionPolicies[key]
		if entry == nil or regionPolicy == nil then
			return
		end

		local list = {}
		for _, v in entry do
			table.insert(list, v)
		end
		local region = resolveRegion(list, regionPolicy)
		for k in region.dismissed do
			entry[k].isDismissed = true
		end

		for k, v in entry do
			local state = {
				isVisible = region.visible[k] == true,
				isDismissed = v.isDismissed,
			}
			if state.isVisible ~= v.state.isVisible or state.isDismissed ~= v.state.isDismissed then
				v.state = state
				v.onChange(state)
			end
		end
	end

	local function register(key, id: number, kind, onChange)
		local v = dict[key] or {}
		dict[key] = v
		v[id] = {
			id = id,
			kind = kind,
			isOpen = false,
			isMounted = false,
			isDismissed = false,
			onChange = onChange,
			state = { isVisible = false, isDismissed = false },
		}
	end

	local function update(key, key2: number, data)
		local entry = dict[key]
		local v = if entry then entry[key2] else nil
		if v == nil then
			return
		end

		if data.isOpen then
			if not v.isOpen or v.claimKey ~= data.claimKey then
				claimedAt += 1
				v.claimedAt = claimedAt
			end
		else
			v.claimedAt = nil
			v.isDismissed = false
		end
		v.isOpen = data.isOpen
		v.isMounted = data.isMounted
		v.claimKey = data.claimKey
		v.priority = data.priority
		recompute(key)
	end

	local function unregister(key, key2: number)
		local entry = dict[key]
		if entry and entry[key2] then
			entry[key2] = nil
			recompute(key)
		end
	end

	return {
		register = register,
		update = update,
		unregister = unregister,
	}
end

local function ScreenRegionProvider(props)
	local manager = React.useMemo(function()
		return createManager(regionPolicies)
	end, {})

	return React.createElement(context.Provider, { value = manager }, props.children)
end

return {
	ScreenRegionProvider = ScreenRegionProvider,
	ScreenRegionContext = context,
	createManager = createManager,
}