local HttpService = game:GetService("HttpService")

local sduiApiStorePostConfigContentType = {
	Json = "Json",
	Proto = "Proto",
}

local byContentType = {
	[sduiApiStorePostConfigContentType.Json] = "application/json",
	[sduiApiStorePostConfigContentType.Proto] = "application/x-protobuf",
}

local function getBodyFromPostConfig(data): string?
	if data.body then
		if data.contentType == sduiApiStorePostConfigContentType.Json then
			return HttpService:JSONEncode(data.body)
		elseif data.contentType == sduiApiStorePostConfigContentType.Proto then
			return buffer.tostring(data.protoMessage.encode(data.body))
		end
	end

	return nil
end

local function getContentTypeHeaderFromPostConfig(p)
	if p.contentType then
		return byContentType[p.contentType]
	end
	return nil
end

return {
	SduiApiStorePostConfigContentType = sduiApiStorePostConfigContentType,
	getBodyFromPostConfig = getBodyFromPostConfig,
	getContentTypeHeaderFromPostConfig = getContentTypeHeaderFromPostConfig,
}