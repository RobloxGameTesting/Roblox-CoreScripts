local HttpService = game:GetService("HttpService")

local guid

local BuildInspirationSession = {}

function BuildInspirationSession:Get()
	if guid == nil then
		guid = HttpService:GenerateGUID(false)
	end
	return guid
end

function BuildInspirationSession:Refresh(): string
	local httpServiceGuid = HttpService:GenerateGUID(false)
	guid = httpServiceGuid
	return httpServiceGuid
end

return BuildInspirationSession