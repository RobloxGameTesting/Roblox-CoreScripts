local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local Rodux = require(parent3.Rodux)
local GameInviteReducer = require(parent.Reducers.GameInviteReducer)

return Rodux.Store.new(GameInviteReducer, nil, { Rodux.thunkMiddleware })