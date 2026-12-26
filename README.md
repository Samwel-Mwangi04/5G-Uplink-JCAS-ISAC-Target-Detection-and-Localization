# 5G-JCAS-Joint-Communication-and-Sensing
This repository contains a MATLAB-based simulation of a Joint Communication and Sensing System (JCAS). The system utilizes both downlink and uplink signals generated using MATLAB 5G Toolbox on the n78 band using Time Division Duplexing (TDD). 

# System Geometry
The modelled system utilizes a bistatic and monostatic sensing geometry. The bistatic geometry is an ellipse, with the base station/Transmitter (defined at the location 0,0 on the 2D cartesian plane) and the User Equipment/Receiver (UE) (defined at the location 200,0 of the cartesian plane) being the foci. The monostatic geometry is realized using the user equipment. 2 targets at locations (150,50) and (60,160), and a clutter located at (100,100) have been studied. The Figure 1 below shows the relationship between the bistatic sensing ellipse and the monostatic sensing circle, whose intersection points give two possible target/clutter locations.

<p align="center">
  <img src="images/Bistatic and Monostatic Localization Diagram.png"
       width="800"
       alt="Bistatic and Monostatic Range Geometry">
</p>

<p align="center">
  <b>Figure 1:</b> Geometric representation of bistatic
  and monostatic range measurements and possible target locations.
</p>

# System Block Diagram
<p align="center">
  <img src="images/system block diagram.png" width="850" alt="Proposed 5G JCAS system block diagram">
</p>

<p align="center">
  <b>Figure 2.</b> System block diagram of the proposed 5G JCAS framework, illustrating communication processing and parallel bistatic and monostatic sensing chains.
</p>
