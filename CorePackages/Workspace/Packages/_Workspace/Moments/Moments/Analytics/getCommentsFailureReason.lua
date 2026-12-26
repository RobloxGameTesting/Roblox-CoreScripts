local dict = {
	AuthenticationRequired = "authentication_required",
	CommentsEndpointDisabled = "endpoint_disabled",
	CommentsDisabledByCreator = "comments_disabled",
	MomentUnavailable = "moment_unavailable",
	MomentNotFound = "moment_unavailable",
	MomentNotVisible = "moment_unavailable",
	ViewerNotEligibleToRead = "not_eligible",
	ViewerNotEligibleToWrite = "not_eligible",
	TextFilterRejected = "text_rejected",
	RateLimited = "rate_limited",
	InvalidCursor = "invalid_cursor",
	InvalidRequest = "invalid_request",
}

local function getCommentsFailureReason(key: string?, p: number?)
	if key ~= nil and dict[key] ~= nil then
		return dict[key]
	end
	if p == 408 or p == 504 then
		return "timeout"
	elseif p == 429 then
		return "rate_limited"
	elseif p == 401 then
		return "authentication_required"
	elseif p ~= nil and p >= 500 then
		return "server_error"
	elseif p ~= nil and p >= 400 then
		return "request_rejected"
	end
	return if p ~= nil then `unknown_{p}` else "unknown"
end

return getCommentsFailureReason