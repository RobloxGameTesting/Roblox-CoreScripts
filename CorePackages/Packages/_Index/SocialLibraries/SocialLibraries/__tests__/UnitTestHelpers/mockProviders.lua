local Packages = script:FindFirstAncestor("Packages")
local RoactRodux = require(Packages.Dev.RoactRodux)
local dependencies = require(script.Parent.Parent.Parent.dependencies)
local Roact = dependencies.Roact
local Rodux = dependencies.Rodux

local mockStyle = require(script.Parent.mockStyle)
local mockNavigation = require(script.Parent.mockNavigation)

local store = Rodux.Store.new(function()
	return {}
end, {}, { Rodux.thunkMiddleware })

return function(p, options)
	options = options or {}
	local store2 = options.store or store

	local children = mockStyle((options.mockNavigation or mockNavigation)(p))

	return Roact.createElement(RoactRodux.StoreProvider, { store = store2 }, { children = children })
end