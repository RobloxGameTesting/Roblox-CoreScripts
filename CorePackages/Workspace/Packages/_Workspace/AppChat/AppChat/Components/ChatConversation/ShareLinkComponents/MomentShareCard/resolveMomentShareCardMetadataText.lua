local function nonEmpty(kind: string?): string? -- 3 equivalent calls inferred from this helper
	return if kind ~= nil and kind ~= "" then kind else nil
end

local function resolveMomentShareCardMetadataText(p: string?, p2: string?, p3: string?)
	return nonEmpty(p) or nonEmpty(p2) or nonEmpty(p3) -- inferred equivalent call
end

return resolveMomentShareCardMetadataText