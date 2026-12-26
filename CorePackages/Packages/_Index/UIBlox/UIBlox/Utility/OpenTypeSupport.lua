local OpenTypeSupport = {}
OpenTypeSupport.__index = OpenTypeSupport

function OpenTypeSupport:getSupportedFeatures(): string
	return "zero, ss03"
end

function OpenTypeSupport:getPasswordStylisticAlternative(): string
	return "zero, ss03"
end

function OpenTypeSupport:getUserNameStylisticAlternative(): string
	return "zero, ss03"
end

return OpenTypeSupport