local verificationPresentation = {
	Native = "Native",
	InAppWebView = "InAppWebView",
	ExternalLink = "ExternalLink",
}

local function resolveVerificationPresentation(a: boolean, b: boolean)
	if a then
		return verificationPresentation.Native
	elseif b then
		return verificationPresentation.InAppWebView
	end

	return verificationPresentation.ExternalLink
end

return {
	VerificationPresentation = verificationPresentation,
	resolveVerificationPresentation = resolveVerificationPresentation,
}