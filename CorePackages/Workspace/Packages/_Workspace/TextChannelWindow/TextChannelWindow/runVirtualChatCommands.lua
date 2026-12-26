local Commands = require(script.Parent.Commands)

return function(text: string, p: string)
	for _, command in Commands do
		for _, alias in command.aliases do
			if text == alias or string.find(text, "^" .. alias .. "%s") ~= nil then
				return command.run(text, p)
			end
		end
	end
	return nil
end