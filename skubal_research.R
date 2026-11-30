# ============================================================================
# THE $450 MILLION QUESTION | Tarik Skubal contract valuation
# Evan Scherr | Public research companion
# ============================================================================
# Historical pitcher data: FanGraphs (https://www.fangraphs.com/)
# Architecture: participation -> workload -> effectiveness -> discounted value.
# Short seasons describe workload, not necessarily injury.
#
# Dependencies: dplyr, tibble, lme4, brglm2
# Run: Rscript --vanilla skubal_research.R bootstrap_list.rds outputs
# Input: list of equally weighted bootstrap draws, each containing draw_id and
# specifications (named R3b and R2 model specifications).
# Source this file to access estimation and simulation functions independently.
# Historical cohort preparation and bootstrap fitting are separate research
# stages; their inputs are not bundled here. This companion does not reproduce
# the full opt-out or information-value analyses.
# ============================================================================

# ============================================================================
# STEP 1: Estimate historical model components
# ============================================================================

refit_simulation_specs <- function(
        participation_data,
        return_data,
        short_data,
        innings_data,
        effectiveness_data,
        candidates = c("R2", "R3a", "R3b")
) {
    
    # --------------------------------------------------------
    # Participation
    # --------------------------------------------------------
    
    participation_data <- participation_data |>
        dplyr::mutate(
            previous_rate =
                200 * prev_war / ip_true
        )
    
    rate_mean <- mean(
        participation_data$previous_rate
    )
    
    rate_sd <- sd(
        participation_data$previous_rate
    )
    
    stopifnot(
        is.finite(rate_mean),
        is.finite(rate_sd),
        rate_sd > 0
    )
    
    participation_data <- participation_data |>
        dplyr::mutate(
            rate_z =
                (previous_rate - rate_mean) /
                rate_sd
        )
    
    participation_model <- glm(
        next_active ~
            year0 +
            prev_ip_50 +
            rate_z +
            recent_war +
            contract_year,
        family = binomial(),
        data = participation_data
    )
    
    # --------------------------------------------------------
    # Return after absence
    # --------------------------------------------------------
    
    return_model <- glm(
        next_active ~ contract_year,
        family = binomial(),
        data = return_data
    )
    
    # --------------------------------------------------------
    # Conditional short season
    # --------------------------------------------------------
    
    short_model <- glm(
        short_100 ~
            contract_year +
            prior_ip_50 +
            return_after_absence,
        family = binomial(),
        data = short_data
    )
    
    # --------------------------------------------------------
    # Conditional innings
    # --------------------------------------------------------
    
    normal_data <- innings_data |>
        dplyr::filter(
            workload_state == "Normal"
        )
    
    normal_model <- lm(
        log_ip ~
            contract_year +
            log_last_ip +
            return_after_absence,
        data = normal_data
    )
    
    normal_innings_error <- residuals(
        normal_model
    )
    
    normal_innings_error <-
        normal_innings_error -
        mean(normal_innings_error)
    
    # --------------------------------------------------------
    # Effectiveness
    # --------------------------------------------------------
    
    effectiveness_data <- effectiveness_data |>
        dplyr::mutate(
            playerid = factor(playerid)
        )
    
    rate_models <- list()
    
    if ("R2" %in% candidates) {
        
        rate_models$R2 <- lm(
            war_per_200 ~
                contract_year +
                last_rate_200 +
                log_ip +
                recent_war +
                return_after_absence,
            weights = ip_true,
            data = effectiveness_data
        )
    }
    
    if ("R3a" %in% candidates) {
        
        rate_models$R3a <- lme4::lmer(
            war_per_200 ~
                contract_year +
                last_rate_200 +
                log_ip +
                recent_war +
                return_after_absence +
                (1 | playerid),
            weights = ip_true,
            REML = TRUE,
            data = effectiveness_data
        )
    }
    
    if ("R3b" %in% candidates) {
        
        rate_models$R3b <- lme4::lmer(
            war_per_200 ~
                contract_year +
                log_ip +
                recent_war +
                return_after_absence +
                (1 | playerid),
            weights = ip_true,
            REML = TRUE,
            data = effectiveness_data
        )
    }
    
    # --------------------------------------------------------
    # Verify residual pairing
    # --------------------------------------------------------
    
    normal_index <-
        effectiveness_data$workload_state == "Normal"
    
    short_index <-
        effectiveness_data$workload_state == "Short"
    
    effectiveness_normal <-
        effectiveness_data[normal_index, ]
    
    stopifnot(
        nrow(normal_data) ==
            nrow(effectiveness_normal),
        
        identical(
            as.character(normal_data$playerid),
            as.character(effectiveness_normal$playerid)
        ),
        
        identical(
            normal_data$season,
            effectiveness_normal$season
        ),
        
        isTRUE(
            all.equal(
                normal_data$ip_true,
                effectiveness_normal$ip_true
            )
        )
    )
    
    # --------------------------------------------------------
    # Construct training-only simulation specifications
    # --------------------------------------------------------
    
    specifications <- lapply(
        candidates,
        function(model_name) {
            
            fit <- rate_models[[model_name]]
            
            mixed <- inherits(fit, "merMod")
            
            if (mixed) {
                
                effectiveness_coef <-
                    lme4::fixef(fit)
                
                tau <- sqrt(
                    as.numeric(
                        lme4::VarCorr(fit)$playerid[1, 1]
                    )
                )
                
                fitted_rate <- predict(
                    fit,
                    re.form = NULL
                )
                
            } else {
                
                effectiveness_coef <- coef(fit)
                tau <- 0
                fitted_rate <- predict(fit)
            }
            
            if (!"last_rate_200" %in%
                names(effectiveness_coef)) {
                
                effectiveness_coef <- c(
                    effectiveness_coef,
                    last_rate_200 = 0
                )
            }
            
            sigma_rate <- sigma(fit)
            
            weighted_error <-
                sqrt(effectiveness_data$ip_true) *
                (
                    effectiveness_data$war_per_200 -
                        fitted_rate
                )
            
            centered_error <- weighted_error -
                ave(
                    weighted_error,
                    effectiveness_data$workload_state,
                    FUN = mean
                )
            
            # Preserve the established mixed-effects
            # residual rescaling procedure.
            
            if (mixed) {
                
                empirical_sd <- sqrt(
                    mean(centered_error^2)
                )
                
                stopifnot(
                    is.finite(empirical_sd),
                    empirical_sd > 0
                )
                
                centered_error <-
                    centered_error *
                    sigma_rate / empirical_sd
            }
            
            normal_pool <- data.frame(
                innings_error =
                    normal_innings_error,
                
                rate_error =
                    centered_error[normal_index]
            )
            
            short_pool <- data.frame(
                ip = effectiveness_data$ip_true[
                    short_index
                ],
                
                rate_error =
                    centered_error[short_index]
            )
            
            spec <- list(
                participation =
                    coef(participation_model),
                
                return =
                    coef(return_model),
                
                short_season =
                    coef(short_model),
                
                normal_innings =
                    coef(normal_model),
                
                effectiveness =
                    effectiveness_coef,
                
                tau = tau,
                
                sigma = sigma_rate,
                
                normal_pool = normal_pool,
                
                short_pool = short_pool,
                
                participation_rate_mean =
                    rate_mean,
                
                participation_rate_sd =
                    rate_sd,
                
                minimum_normal_ip = 100,
                
                maximum_normal_ip = 251
            )
            
            stopifnot(
                all(is.finite(spec$participation)),
                all(is.finite(spec$return)),
                all(is.finite(spec$short_season)),
                all(is.finite(spec$normal_innings)),
                all(is.finite(spec$effectiveness)),
                is.finite(spec$tau),
                is.finite(spec$sigma)
            )
            
            spec
        }
    )
    
    names(specifications) <- candidates
    
    list(
        specifications = specifications,
        
        fits = list(
            participation = participation_model,
            return = return_model,
            short_season = short_model,
            normal_innings = normal_model,
            effectiveness = rate_models
        )
    )
}

fit_bias_reduced_participation <- function(data) {
    
    rate_mean <- mean(data$previous_rate)
    
    rate_sd <- sd(data$previous_rate)
    
    stopifnot(
        is.finite(rate_mean),
        is.finite(rate_sd),
        rate_sd > 0
    )
    
    data$rate_z <-
        (data$previous_rate - rate_mean) /
        rate_sd
    
    fit <- stats::glm(
        
        next_active ~
            year0 +
            prev_ip_50 +
            rate_z +
            recent_war +
            contract_year,
        
        family = stats::binomial(),
        
        data = data,
        
        method = brglm2::brglmFit,
        
        type = "AS_mean"
    )
    
    stopifnot(
        isTRUE(fit$converged),
        all(is.finite(stats::coef(fit)))
    )
    
    list(
        fit = fit,
        coefficients = stats::coef(fit),
        rate_mean = rate_mean,
        rate_sd = rate_sd
    )
}

update_simulation_spec <- function(
        spec,
        result
) {
    
    spec$participation <-
        result$coefficients
    
    spec$participation_rate_mean <-
        result$rate_mean
    
    spec$participation_rate_sd <-
        result$rate_sd
    
    spec
}

# ============================================================================
# STEP 2: Simulate annual career trajectories
# ============================================================================

generate_career_randomness <- function() {
    
    list(
        persistent_z = rnorm(1),
        
        participation_u = runif(9),
        
        short_season_u = runif(9),
        
        normal_pool_u = runif(9),
        
        short_pool_u = runif(9)
    )
}

pool_index <- function(u, n) {
    min(n, floor(u * n) + 1L)
}

simulate_career_unified <- function(
        spec,
        init,
        randomness,
        long_absence_return = 0
) {
    
    stopifnot(
        is.finite(init$ip_29),
        init$ip_29 > 0,
        is.finite(init$war_29),
        is.finite(init$recent_war),
        long_absence_return >= 0,
        long_absence_return <= 1
    )
    
    bp <- spec$participation
    br <- spec$return
    bs <- spec$short_season
    bi <- spec$normal_innings
    be <- spec$effectiveness
    
    # Draw persistent effectiveness once per career
    
    persistent_effect <-
        spec$tau * randomness$persistent_z
    
    # Initialize precontract state
    
    previous_ip <- init$ip_29
    previous_war <- init$war_29
    
    last_active_ip <- init$ip_29
    last_active_war <- init$war_29
    
    recent_war <- init$recent_war
    
    years_since_active <- 1L
    consecutive_absences <- 0L
    
    # Allocate output vectors
    
    active_out <- integer(9)
    workload_out <- rep("Inactive", 9)
    
    ip_out <- numeric(9)
    war_out <- numeric(9)
    
    p_active_out <- numeric(9)
    p_short_out <- rep(NA_real_, 9)
    
    clipped_low_out <- logical(9)
    clipped_high_out <- logical(9)
    
    for (t in 1:9) {
        
        # ----------------------------------------------------
        # A. Participation and return
        # ----------------------------------------------------
        
        if (consecutive_absences == 0L) {
            
            previous_rate <-
                200 * previous_war / previous_ip
            
            rate_z <-
                (previous_rate -
                     spec$participation_rate_mean) /
                spec$participation_rate_sd
            
            eta_active <-
                bp[["(Intercept)"]] +
                bp[["year0"]] * as.integer(t == 1) +
                bp[["prev_ip_50"]] * previous_ip / 50 +
                bp[["rate_z"]] * rate_z +
                bp[["recent_war"]] * recent_war +
                bp[["contract_year"]] * (t - 1)
            
            p_active <- plogis(eta_active)
            
        } else if (consecutive_absences == 1L) {
            
            p_active <- plogis(
                br[["(Intercept)"]] +
                    br[["contract_year"]] * (t - 1)
            )
            
        } else {
            
            p_active <- long_absence_return
        }
        
        p_active_out[t] <- p_active
        
        active <- as.integer(
            randomness$participation_u[t] < p_active
        )
        
        if (active == 0L) {
            
            previous_ip <- 0
            previous_war <- 0
            
            consecutive_absences <-
                consecutive_absences + 1L
            
            years_since_active <-
                years_since_active + 1L
            
            next
        }
        
        # ----------------------------------------------------
        # B. Conditional workload state
        # ----------------------------------------------------
        
        return_after_absence <-
            as.integer(years_since_active > 1)
        
        eta_short <-
            bs[["(Intercept)"]] +
            bs[["contract_year"]] * t +
            bs[["prior_ip_50"]] * last_active_ip / 50 +
            bs[["return_after_absence"]] *
            return_after_absence
        
        p_short <- plogis(eta_short)
        
        p_short_out[t] <- p_short
        
        is_short <- as.integer(
            randomness$short_season_u[t] < p_short
        )
        
        # ----------------------------------------------------
        # C. Conditional innings and paired innovation
        # ----------------------------------------------------
        
        if (is_short == 1L) {
            
            j <- pool_index(
                randomness$short_pool_u[t],
                nrow(spec$short_pool)
            )
            
            simulated_ip <- spec$short_pool$ip[j]
            
            simulated_rate_error <-
                spec$short_pool$rate_error[j]
            
            workload_out[t] <- "Short"
            
        } else {
            
            j <- pool_index(
                randomness$normal_pool_u[t],
                nrow(spec$normal_pool)
            )
            
            predicted_log_ip <-
                bi[["(Intercept)"]] +
                bi[["contract_year"]] * t +
                bi[["log_last_ip"]] * log(last_active_ip) +
                bi[["return_after_absence"]] *
                return_after_absence
            
            raw_ip <- exp(
                predicted_log_ip +
                    spec$normal_pool$innings_error[j]
            )
            
            clipped_low_out[t] <-
                raw_ip < spec$minimum_normal_ip
            
            clipped_high_out[t] <-
                raw_ip > spec$maximum_normal_ip
            
            simulated_ip <- pmin(
                pmax(raw_ip, spec$minimum_normal_ip),
                spec$maximum_normal_ip
            )
            
            simulated_rate_error <-
                spec$normal_pool$rate_error[j]
            
            workload_out[t] <- "Normal"
        }
        
        # ----------------------------------------------------
        # D. Effectiveness and WAR
        # ----------------------------------------------------
        
        last_rate_200 <-
            200 * last_active_war / last_active_ip
        
        predicted_rate <-
            be[["(Intercept)"]] +
            be[["contract_year"]] * t +
            be[["last_rate_200"]] * last_rate_200 +
            be[["log_ip"]] * log(simulated_ip) +
            be[["recent_war"]] * recent_war +
            be[["return_after_absence"]] *
            return_after_absence +
            persistent_effect
        
        simulated_rate <-
            predicted_rate +
            simulated_rate_error / sqrt(simulated_ip)
        
        simulated_war <-
            simulated_rate * simulated_ip / 200
        
        # ----------------------------------------------------
        # E. Store outcomes and update state
        # ----------------------------------------------------
        
        active_out[t] <- 1L
        ip_out[t] <- simulated_ip
        war_out[t] <- simulated_war
        
        previous_ip <- simulated_ip
        previous_war <- simulated_war
        
        last_active_ip <- simulated_ip
        last_active_war <- simulated_war
        
        consecutive_absences <- 0L
        years_since_active <- 1L
    }
    
    tibble::tibble(
        contract_year = 1:9,
        active = active_out,
        workload = workload_out,
        ip = ip_out,
        war = war_out,
        p_active = p_active_out,
        p_short = p_short_out,
        clipped_low = clipped_low_out,
        clipped_high = clipped_high_out,
        persistent_effect = persistent_effect
    )
}

make_persistent_spec <- function(
        spec,
        delta
) {
    
    shifted_spec <- spec
    
    shifted_spec$effectiveness["(Intercept)"] <-
        shifted_spec$effectiveness["(Intercept)"] +
        delta
    
    shifted_spec
}

# ============================================================================
# STEP 3: Translate production into contract value
# ============================================================================

# Discounted valuation of complete annual WAR paths (USD).
# Equal weight per row; supply equally sized bootstrap groups for equal draw weights.
value_careers <- function(war, guarantee, price = 1e7, growth = .03,
                          discount = .05, bonus_share = .1) {
  stopifnot(is.matrix(war), nrow(war)>0, ncol(war)>0, all(is.finite(war)),
            guarantee>=0, price>0, growth > -1, discount > -1,
            bonus_share>=0, bonus_share<=1)
  t <- seq_len(ncol(war))
  production <- drop(war %*% (price * (1+growth)^(t-1)/(1+discount)^t))
  cost_factor <- bonus_share + (1-bonus_share)*mean((1+discount)^(-t))
  surplus <- production - guarantee*cost_factor
  data.frame(expected_war=mean(rowSums(war)), production_pv=mean(production),
             cost_pv=guarantee*cost_factor, expected_surplus=mean(surplus),
             reservation_price=mean(production)/cost_factor,
             break_even_war_price=if(mean(production)>0) price*guarantee*cost_factor/mean(production) else NA_real_,
             probability_break_even=mean(surplus>=0))
}

# ============================================================================
# STEP 4: Compare projections using common random numbers
# ============================================================================

run_research <- function(draws, output_dir, careers_per_draw = 200L,
                         seed = 20271900L) {
    stopifnot(is.list(draws), length(draws) > 0L,
              careers_per_draw > 0, careers_per_draw == as.integer(careers_per_draw))
    if (!requireNamespace("tibble", quietly = TRUE)) stop("Install tibble")
    ids <- vapply(draws, function(d) as.integer(d$draw_id), integer(1))
    stopifnot(!anyNA(ids), !anyDuplicated(ids))
    init <- list(ip_29 = 158 + 2/3, war_29 = 5.2086, recent_war = 17.9609)
    models <- c("R3b", "R2")
    results <- lapply(draws, function(d) {
        set.seed(seed + d$draw_id)
        random <- replicate(careers_per_draw, generate_career_randomness(),
                            simplify = FALSE)
        setNames(lapply(models, function(model) {
            spec <- d$specifications[[model]]
            stopifnot(is.list(spec))
            t(vapply(random, function(z) {
                simulate_career_unified(spec, init, z)$war
            }, numeric(9)))
        }), models)
    })
    paths <- setNames(lapply(models, function(model) {
        do.call(rbind, lapply(results, `[[`, model))
    }), models)
    # Equal numbers of careers per draw preserve equal bootstrap weights.
    valuation <- do.call(rbind, lapply(models, function(model) {
        do.call(rbind, lapply(c(8L, 9L), function(years) {
            guarantee <- if (years == 9L) 450e6 else 400e6
            cbind(model = model, years = years, guarantee = guarantee,
                  value_careers(paths[[model]][, seq_len(years), drop = FALSE],
                                guarantee, bonus_share = if (years == 9L) .1 else 0))
        }))
    }))
    annual <- do.call(rbind, lapply(models, function(model) {
        x <- paths[[model]]
        data.frame(model = model, age = 30:38, mean_war = colMeans(x),
                   lower_95 = apply(x, 2, quantile, probs = .025),
                   upper_95 = apply(x, 2, quantile, probs = .975))
    }))
    dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
    saveRDS(paths, file.path(output_dir, "war_paths.rds"))
    write.csv(valuation, file.path(output_dir, "valuation.csv"), row.names = FALSE)
    write.csv(annual, file.path(output_dir, "annual_projection.csv"), row.names = FALSE)
    writeLines(capture.output(sessionInfo()), file.path(output_dir, "session_info.txt"))
    invisible(list(paths = paths, valuation = valuation, annual = annual))
}

# ============================================================================
# STEP 5: Arithmetic check and command-line entry point
# ============================================================================

check_valuation <- function() {
    result <- value_careers(matrix(c(3, 2, 1), nrow = 1), 45e6,
                            growth = 0, discount = 0, bonus_share = 0)
    stopifnot(isTRUE(all.equal(result$expected_war, 6)),
              isTRUE(all.equal(result$expected_surplus, 15e6)),
              isTRUE(all.equal(result$reservation_price, 60e6)))
    invisible(TRUE)
}

if (sys.nframe() == 0L) {
    check_valuation()
    args <- commandArgs(trailingOnly = TRUE)
    if (length(args) != 2L) {
        stop("Usage: Rscript skubal_research.R bootstrap_list.rds outputs")
    }
    result <- run_research(readRDS(args[1]), args[2])
    print(result$valuation)
}
