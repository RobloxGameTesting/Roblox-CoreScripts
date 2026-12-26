local DataHydration = script:FindFirstAncestor("DataHydration")

local HttpService = game:GetService("HttpService")

local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local DataStatus = DataHydrationTypes.DataStatus

local function jsonOk(value)
	return { statusCode = 200, responseBody = HttpService:JSONEncode(value) }
end

local function awaitReady(p, timeout: number?)
	local endTime = os.clock() + (timeout or 3)
	while p.status(false) == DataStatus.NotReady and not (os.clock() > endTime) do
		task.wait()
	end
end

return {
	jsonOk = jsonOk,
	awaitReady = awaitReady,
}