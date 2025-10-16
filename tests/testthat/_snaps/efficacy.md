# Efficacy preprocessing works

    Code
      waldo::compare(expected, preprocess_efficacy(efficacy_data[sample(nrow(
        efficacy_data)), ], vs_info)[order(vaccine, vaccine_type, serotype, dose), ])
    Output
      v No differences

