local HttpResponse = {}
HttpResponse.__index = HttpResponse
function HttpResponse:__tostring(): string
	local texts = {}

	for k, item in pairs(self) do
		table.insert(texts, string.format("%s = %s", tostring(k), tostring(item)))
	end
	table.sort(texts)

	return "<HttpResponse: " .. table.concat(texts, ", ") .. ">"
end

function HttpResponse.success(responseCode, responseBody)
	return setmetatable({
		responseCode = responseCode,
		responseBody = responseBody,
	}, HttpResponse)
end

function HttpResponse.error(httpError)
	return setmetatable({ HttpError = httpError }, HttpResponse)
end

return HttpResponse