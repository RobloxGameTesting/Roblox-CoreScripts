local function builderIcon(name: string, variant: string?)
	return { isFoundationIcon = true, name = name, variant = variant or "Regular" }
end

return builderIcon