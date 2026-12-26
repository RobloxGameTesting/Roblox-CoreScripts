local Data = {}

Data.OperationData = require(script.OperationData).OperationData
local MutationData = require(script.MutationData)
Data.MutationData = MutationData.MutationData

local QueryData = require(script.QueryData)
Data.QueryData = QueryData.QueryData

return Data