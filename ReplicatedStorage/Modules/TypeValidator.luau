local Validator = {}

local function ValidateTypes(Data, Schema)
	if typeof(Data) ~= "table" then return false end

	for key, expected in Schema do
		if typeof(expected) == "table" then
			if not ValidateTypes(Data[key], expected) then
				return false
			end
		elseif typeof(Data[key]) ~= expected then
			return false
		end
	end

	return true
end

function Validator.Validate(Data, Schema)
	return ValidateTypes(Data, Schema)
end

return Validator
