local Http = script:FindFirstAncestor("Http")
local parent = Http.Parent

local UpdateFetchingStatus = require(Http.Actions).UpdateFetchingStatus
local BatchUpdateFetchingStatus = require(Http.Actions).BatchUpdateFetchingStatus
local Cryo = require(parent.Cryo)

local function mapStatusToValue(fetchingStatuses)
	local result = {}
	for _, fetchingStatus in pairs(fetchingStatuses) do
		local key = fetchingStatus.key
		local status = fetchingStatus.status

		local v = if status ~= nil then status else Cryo.None

		result[key] = v
	end

	return result
end

return function(options, data)
	options = options or {}

	if data.type == UpdateFetchingStatus.name then
		local key = data.key
		local status = data.status

		local v = if status ~= nil then status else Cryo.None

		options = Cryo.Dictionary.join(options, { [key] = v })
	end

	if data.type == BatchUpdateFetchingStatus.name then
		local fetchingStatuses = data.fetchingStatuses
		options = Cryo.Dictionary.join(options, mapStatusToValue(fetchingStatuses))
	end

	return options
end