local CorePackages = game:GetService("CorePackages")

local Rodux = require(CorePackages.Packages.Rodux)

local PromptRequestReducer = require(script.PromptRequestReducer)

local combinedReducers = Rodux.combineReducers({ promptRequest = PromptRequestReducer })

return combinedReducers