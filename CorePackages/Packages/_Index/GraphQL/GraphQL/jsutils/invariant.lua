local function invariant(flag, value: string?)
	if not flag then
		error(value or "Unexpected invariant triggered.")
	end
end

return { invariant = invariant }