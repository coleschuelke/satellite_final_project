# Satellite System Signal Processing — Final Project

## Core Objectives

1. **Normalized Signal Power Time History**
   Produce a time history of the normalized signal power over the full data interval. This time history should clearly show the intervals over which a frame of the dominant signal is present.

2. **Power Spectrum Estimate (Periodogram)**
   Produce a power spectrum estimate (periodogram) of the Starlink signal over the full extent of one dominant-signal frame. You should see the 4-subcarrier-wide gutter at the center of the channel, as shown stylistically in Fig. 5 of [4].

3. **Full-Data Cross-Correlation (PSS + SSS)**
   For the full length of the data, perform cross-correlation against a local replica of the combined PSS + SSS, as done in PS4.7 and PS4.8. Adjust your CFO estimate to maximize the correlation power. The resulting correlation magnitude time history should look similar to Fig. 3 from [5].

4. **Frame-by-Frame Signal Acquisition**
   Perform frame-by-frame acquisition of the dominant Starlink signal based on your PSS + SSS replica over the full length of the data. For each frame, estimate:
   - The receiver time at the beginning of the frame.
   - The carrier frequency offset (CFO) at this time.

5. **Empirical Noise Variance ($\sigma_{IQ}^2$) Estimation**
   Estimate two values of $\sigma_{IQ}^2$ empirically as part of your acquisition procedure:
   - $\sigma_{IQ}^2$ corresponding to the heightened noise floor within a frame of the dominant signal.
   - $\sigma_{IQ}^2$ corresponding to the lower noise floor in frame slots where the dominant signal is not present.

6. **Detection Threshold Selection**
   Choose a detection threshold against which to compare your detection statistic $Z$. When forming $Z$, normalize your complex accumulations $S_k$ by dividing them by $\sigma_{IQ}$ as described in lecture. The quantity $\lambda_0$ produced by `performAcqHypothesisCalcs` from PS6.9 will serve as your detection threshold for your chosen probability of false alarm ($P_F$).

7. **Starlink Demodulation & Equalization Review**
   Read Section VI of [3] to understand the steps required for Starlink demodulation. Pay close attention to:
   - The per-OFDM-symbol time delay $\tau_{mi}$ and phase offset $\phi_{mi}$.
   - How equalization should be performed for each frame using the SSS.

8. **QPSK-Heavy Frame & Symbol Identification**
   Taking Eqs. (15) and (16) from [3] as the signal model over one frame, identify a dominant-signal frame that has a large percentage of QPSK-modulated OFDM symbols. As described in Section VI.C of [3], the constellation values for QPSK-modulated symbols are:
   $$C_{\text{QPSK}} = \{1, j, -1, -j\}$$
   *(Hint: Consult Fig. 5 in [3] to see how the OFDM symbols in a set of 1009 exemplar frames are modulated.)* For your chosen QPSK-heavy frame, identify the OFDM symbol indices $i \in \{2, N_{sf} - 1\}$ that are composed purely of QPSK-modulated information symbols $X_{mik}$.

9. **Symbol Estimation & Fine Synchronization**
   Obtain estimates $\hat{X}_{mik}$ of all QPSK-modulated symbols over your selected frame, adhering to the following requirements:
   - Normalize your estimates so that $|\hat{X}_{mik}| = 1$ for all $i, k$.
   - Exclude estimates of the gutter subcarriers $k \in K_g$.
   - Make small adjustments to the phase and start time of each OFDM symbol to account for variations in $\phi_{mi}$ and $\tau_{mi}$ (see Eqs. (23) and (24) in [3]). Rather than implementing traditional tracking loops, take advantage of the SSS (for $i = 1$) and the known edge pilots (for $i = 2, \dots, N_{sf} - 1$) to estimate $\phi_{mi}$ and $\tau_{mi}$ in the frequency domain.

---

## Extra Credit

1. **60-Bit T-Code Identification**
   Section VIII of [3] reveals that nearly all QPSK-modulated information symbols in the Starlink Ku-band downlink are low-entropy "tessellation codes" (T-codes). Identify the 60-bit T-code sequence corresponding to your chosen QPSK-heavy frame.

2. **Signal Replica Generation & $C/N_0$ Estimation**
   Based on the PSS, SSS, edge pilots, and the identified T-code, generate a local replica of the Starlink signal for your chosen frame (filling in remaining symbols with $X_{mik} = 0$). Use this replica to estimate the $C/N_0$ of the dominant Starlink signal over that frame.
---

## References

1. **[1]** GPS Directorate, "Systems engineering and integration Interface Specification IS-GPS-200L," 2020. [http://www.gps.gov/technical/icwg/](http://www.gps.gov/technical/icwg/).
2. **[2]** Z. M. Komodromos and T. E. Humphreys, "Signal parameter estimation and demodulation of the OneWeb Ku-Band downlink," *npj Wireless Technology*, vol. 2, no. 7, pp. 1–10, 2026.
3. **[3]** W. Qin, M. L. Psiaki, J. R. Bowman, and T. E. Humphreys, "Pilots and other predictable elements in the Starlink Ku-band downlink," *npj Wireless Technology*, vol. 2, no. 1, p. 69, 2026.
4. **[4]** T. E. Humphreys, P. A. Iannucci, Z. M. Komodromos, and A. M. Graff, "Signal structure of the Starlink Ku-band downlink," *IEEE Transactions on Aerospace and Electronic Systems*, vol. 59, pp. 6016–6030, Oct. 2023.
5. **[5]** W. Qin, A. M. Graff, Z. L. Clements, Z. M. Komodromos, and T. E. Humphreys, "Timing properties of the Starlink Ku-band downlink," *IEEE Transactions on Aerospace and Electronic Systems*, vol. 62, pp. 727–744, 2026.