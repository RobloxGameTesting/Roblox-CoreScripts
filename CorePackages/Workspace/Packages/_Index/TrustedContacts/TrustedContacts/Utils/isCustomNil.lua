return function(items): boolean
	return items == nil or items == "" or items == -1 or typeof(items) == "table" and next(items) == nil
end