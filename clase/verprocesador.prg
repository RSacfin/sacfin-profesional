clear
on error *
strComputer = "."
objWMIService = GetObject("winmgmts:"+ "{impersonationLevel=impersonate}!\\" + strComputer + "\root\cimv2")
	 colOSes = objWMIService.ExecQuery("Select * from Win32_OperatingSystem")
For Each objOS in colOSes
  ? "Computer Name: " + objOS.CSName

  ? "Operating System"
  ? "  Caption: " + objOS.Caption 
  ? "  Version: " + objOS.Version 
  ? "  BuildNumber: " + objOS.BuildNumber 
  ? "  BuildType: " + objOS.BuildType
  ? "  OSProductSuite: " + transform(objOS.OSProductsuite )
  ? "  OSArchitecture: " + transform(objOS.OSArchitecture)
  ?
Next

? "Processors"

 colCompSys = objWMIService.ExecQuery("Select * from Win32_ComputerSystem")
For Each objCS in colCompSys
  ? "  NumberOfProcessors: " + transform(objCS.NumberOfProcessors)
  ? "  NumberOfLogicalProcessors: " + transform(objCS.NumberOfLogicalProcessors)
  ? "  PCSystemType: " + transform(objCS.PCSystemType)
Next

 colProcessors = objWMIService.ExecQuery("Select * from Win32_Processor")
For Each objProcessor in colProcessors
  ? "  Manufacturer: " + objProcessor.Manufacturer
  ? "  Name: " + objProcessor.Name
  ? "  Description: " + objProcessor.Description
  ? "  ProcessorID: " + objProcessor.ProcessorID
  ? "  Architecture: " + transform(objProcessor.Architecture)
  ? "  AddressWidth: " + transform(objProcessor.AddressWidth)
  ? "  NumberOfCores: " + transform(objProcessor.NumberOfCores)
  ? "  DataWidth: " + transform(objProcessor.DataWidth)
  ? "  Family: " + transform(objProcessor.Family)
  ? "  MaximumClockSpeed: " + transform(objProcessor.MaxClockSpeed)
Next