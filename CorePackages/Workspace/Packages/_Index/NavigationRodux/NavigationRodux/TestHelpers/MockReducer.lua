local NavigationRodux = script:FindFirstAncestor("NavigationRodux")
local parent = NavigationRodux.Parent

local Cryo = require(parent.Cryo)

local function MockReducer(p, p2)
	p = p or { Navigation = { lockNavigationActions = nil } }
	if p2.type == "ApplySetNavigationLocked" then
		if p.Navigation.lockNavigationActions == p2.locked then
			return p
		end
		return {
			Navigation = Cryo.Dictionary.join(p.Navigation, {
				lockNavigationActions = p2.locked or false,
			}),
		}
	end

	return p
end

return MockReducer