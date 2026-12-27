# 5G-JCAS-Joint-Communication-and-Sensing
This repository contains a MATLAB-based simulation of a Joint Communication and Sensing System (JCAS). The system utilizes both downlink and uplink signals generated using MATLAB 5G Toolbox on the n78 band using Time Division Duplexing (TDD), to perform both communication and sensing functions. Figure 1 and 2 shows the Self-Ambiguity Function (SAF) of the generated downlink signal and the Delay vs Doppler plot respectively.

<p align="center">
  <img src="images/SAF.jpg"
       width="400"
       alt="Bistatic and Monostatic Range Geometry">
</p>

<p align="center">
  <b>Figure 1:</b> Self-Ambiguity Function (SAF) of the generated downlink signal
</p>

<p align="center">
  <img src="images/DelayvsDoppler.png"
       width="400"
       alt="Bistatic and Monostatic Range Geometry">
</p>

<p align="center">
  <b>Figure 2:</b> Delay vs Doppler plot
</p>

# System Geometry
The modelled system utilizes a bistatic and monostatic sensing geometry. The bistatic geometry is an ellipse, with the base station/Transmitter (defined at the location 0,0 on the 2D cartesian plane) and the User Equipment/Receiver (UE) (defined at the location 200,0 of the cartesian plane) being the foci. The monostatic geometry is realized using the user equipment. 2 targets at locations (150,50) and (60,160), and a clutter located at (100,100) have been studied. The Figure 3 below shows the relationship between the bistatic sensing ellipse and the monostatic sensing circle, whose intersection points give two possible target/clutter locations.

<p align="center">
  <img src="images/Bistatic and Monostatic Localization Diagram.png"
       width="600"
       alt="Bistatic and Monostatic Range Geometry">
</p>

<p align="center">
  <b>Figure 3:</b> Geometric representation of bistatic
  and monostatic range measurements and possible target locations.
</p>


# System Block Diagram
The Figure 4 shows the block diagram of the JCAS system. The composite signal received at the UE terminal is composed of the reference downlink communication signal, surveillance downlink signals reflected off the targets along the bistatic sensing path and surveillance uplink signals reflected off the targets along the monostatic sensing path. This received signal is processed for communication data recovery and at the same time, it is used to reconstruct the reference downlink signal. The reconstructed downlink signal is used together with the surveillance downlink signal to compute the Cross-Ambiguity Function (CAF) and perform target detection using Cell-Averaging Constant False Alarm Rate (CA-CFAR) detector on the Range-Doppler Map (RDM) for the bistatic chain. The surveillance uplink signal is similarly used alongside the local copy of the uplink signal available at the UE terminal to compute CAF and perform detection for the monostatic chain. The bistatic and monostatic results are fused to perform target/clutter localization.  

<p align="center">
  <img src="images/system block diagram.png" width="700" alt="Proposed 5G JCAS system block diagram">
</p>

<p align="center">
  <b>Figure 4.</b> System block diagram of the 5G JCAS system
</p>

# MATLAB Code
The system is implemented on MATLAB and the scripts can be run in the following order:

- `MainUL.m` - Runs the `powerBudgetAnalysis.m` function, generates the reference uplink signals, processed surveillance uplink signals, computes CAF for the monostatic sensing chain and performs detection. 
- `MainDL.m` - Generates the reference downlink signals, processed surveillance downlink signals, computes CAF for the bistatic sensing chain and performs detection.
- `position.m` - Resolves the possible locations of the targets and clutter based on the ellipse-circle intersection points.
- `CAFmonostaticdoppler.m` - Simulates Doppler effect on the propagated uplink signals using a motion model for the targets, computes CAF and performs detection.
- `CAFbistaticdoppler.m` - Simulates Doppler effect on the propagated downlink signals using a motion model for the targets, computes CAF and performs detection.
- `position2.m` - Resolves the new possible locations of the targets and clutter based on the new ellipse-circle intersection points, relative to the motion of the UE terminal and the targets.
- `communication_downlink.m` - Performs communication chain signal processing functions to recover the transmitted symbols and evaluates the quality of communication under sensing conditions.

# Results
### 5G JCAS System Architecture and Localization Geometry

<table>
  <tr>
    <td align="center" width="50%">
      <img src="images/uplinkmonostatic.png" width="100%" alt="Bistatic and monostatic range geometry">
      <br>
      <b>Figure 1:</b> Bistatic and monostatic range geometry.
    </td>
    <td align="center" width="50%">
      <img src="images/downlinkbistatic.png" width="100%" alt="5G JCAS system block diagram">
      <br>
      <b>Figure 2:</b> Proposed 5G JCAS system architecture.
    </td>
  </tr>
</table>
