# Roadmap

The current implementation of the **pviem** package provides a solid
foundation for estimating polio immunity levels. However, several
enhancements could further improve the package’s functionality and
scope:

## Supplementary immunization activities (SIAs)

The current version does not incorporate supplementary immunization
activities (SIAs)—mass vaccination campaigns conducted outside routine
immunization schedules. SIAs play a critical role in polio eradication
efforts, particularly in outbreak response and campaign settings.
Including SIA data would provide a more complete picture of population
immunity.

**Proposed enhancement**: Extend the package to accept SIA datasets as
optional inputs, allowing the immunity estimation pipeline to account
for both routine immunization and campaign-based coverage when
calculating immunity levels.

## Overlapping vaccination schedules

The current implementation assumes non-overlapping vaccination periods
for different vaccine types within the same vaccine family. For
instance, with `OPV` vaccines, the package assumes that trivalent `OPV`
(tOPV) and bivalent `OPV` (`bOPV`) are used in distinct, non-overlapping
time periods.

However, this assumption does not always hold in practice. Many
countries experienced transition periods where multiple `OPV`
formulations were used concurrently—particularly during the global
switch from `tOPV` to `bOPV`. During these transitions, districts or
vaccination sites may have administered both vaccine types
simultaneously.

**Proposed enhancement**: Extend the package to handle overlapping
vaccination schedules by:

- Allowing users to specify time periods for each vaccine type with
  potential overlaps
- Implementing allocation rules when multiple vaccine types are
  administered in the same year
- Adjusting immunity calculations to account for children who may have
  received mixed vaccine schedules

This would better reflect real-world vaccination programs and improve
accuracy during vaccine transition periods.
