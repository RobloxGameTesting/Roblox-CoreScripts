local CorePackages = game:GetService("CorePackages")
local parent = script.Parent

local SettingsReducer = require(parent.Reducers.SettingsReducer)
local Rodux = require(CorePackages.Packages.Rodux)
local Store = Rodux.Store

local SettingsState = {}

function SettingsState:Destruct()
	self.store:destruct()
end

SettingsState.store = Store.new(SettingsReducer, nil, { Rodux.thunkMiddleware })

return SettingsState