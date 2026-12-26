local parent = script.Parent.Parent
local parent2 = parent.Parent
local addRawValueMethodToEnum = require(parent.Utility.addRawValueMethodToEnum)
local enumerate = require(parent2.enumerate)

local options = {
	None = "None",
	Apple = "Apple",
	Google = "Google",
	Amazon = "Amazon",
	Xbox = "Xbox",
	UWP = "UWP",
	Web = "Web",
	Maquettes = "Maquettes",
	Palisades = "Palisades",
}

local result = enumerate(script.Name, options)

addRawValueMethodToEnum(result, options)

return result