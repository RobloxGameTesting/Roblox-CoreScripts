local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")

local AppShellReducer = require(script.Parent.Reducers.AppShellReducer)
local Rodux = require(CorePackages.Packages.Rodux)

local AppState = {}

function AppState:Destruct()
	self.store:destruct()
end

local list = { Rodux.thunkMiddleware }

AppState.store = Rodux.Store.new(AppShellReducer, {}, list, nil)
return AppState