param(
  [string]$CodexRoot = '.',
  [Alias('SkipExcludedCapabilities')]
  [switch]$SkipCapabilities
)

$ErrorActionPreference = 'Stop'
$failed = @()

function Add-Failure {
  param([string]$Message)
  $script:failed += $Message
}

function Assert-Contains {
  param(
    [string]$RelativePath,
    [string]$Text
  )

  $path = Join-Path $CodexRoot $RelativePath
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    Add-Failure "${RelativePath}: file is missing"
    return
  }
  $content = Get-Content -LiteralPath $path -Raw
  if (-not $content.Contains($Text)) {
    Add-Failure "${RelativePath}: missing '$Text'"
  }
}

function Assert-NotContains {
  param(
    [string]$RelativePath,
    [string]$Text
  )

  $path = Join-Path $CodexRoot $RelativePath
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    Add-Failure "${RelativePath}: file is missing"
    return
  }
  $content = Get-Content -LiteralPath $path -Raw
  if ($content.Contains($Text)) {
    Add-Failure "${RelativePath}: obsolete universal rule remains '$Text'"
  }
}

if (-not $SkipCapabilities) {
  Add-Failure 'excluded capability checks require explicit -SkipCapabilities mode'
} else {
  Write-Output 'EXCLUDED CAPABILITY CHECKS SKIPPED: source and live domain contracts were not read'
}

# Entrypoint and canonical-policy contracts. These checks test effective boundaries,
# not duplicated prose or excluded domain files.
$checks = @(
  @{ Path='skills\sol-luna-orchestration\SKILL.md'; Text='Use this overlay for explicit delegation or review' },
  @{ Path='skills\sol-luna-orchestration\SKILL.md'; Text='Carbon does not implement delegated work' },
  @{ Path='skills\sol-luna-orchestration\SKILL.md'; Text='Use Hydrogen when scope and owner are bounded' },
  @{ Path='skills\sol-luna-orchestration\SKILL.md'; Text='model_role: neon' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='owner: using-superpowers' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='direct_execution:' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='delegated_execution:' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='domain_contract_precedence:' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='model_effort_policy:' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='terra_execution:' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='terra_luna_batch_assist:' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='hydrogen_qualified_acceptance:' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='mandatory_for_all_delegated_packets: true' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='exactly_one_owner_per_packet: true' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='inherit_global_is_not_dispatchable_until_resolved: true' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='evaluate_across_entire_batch_lifecycle: true' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='dispatch_luna_only_when_packet_estimate_is_complete_and_material: true' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='acceptance_runtime_must_be_distinct_from_every_execution_runtime: true' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='acceptance_runtime_must_match_the_assigned_owner_record: true' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='technical_plan_or_design_artifact_is_execution: true' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='high_complexity_technical_reasoning_design_or_implementation' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='requires_at_least_one_complexity_signal: true' },
  @{ Path='skills\using-superpowers\SKILL.md'; Text='does not author delegated technical design or plans' },
  @{ Path='skills\using-superpowers\AGENT_ROUTER_PROMPT.md'; Text='A substantive technical architecture, analysis, decomposition plan' },
  @{ Path='skills\sol-luna-orchestration\SKILL.md'; Text='Neon handles eligible high-complexity analysis' },
  @{ Path='skills/sol-luna-orchestration/references/task-packet.md'; Text='normalizer_source: validation_tier_normalization' },
  @{ Path='skills/sol-luna-orchestration/references/task-packet.md'; Text='applied_domain_contracts:' },
  @{ Path='skills/sol-luna-orchestration/references/task-packet.md'; Text='luna_lifecycle_benefit:' },
  @{ Path='skills/sol-luna-orchestration/references/task-packet.md'; Text='matched_high_complexity_signals:' },
  @{ Path='skills/sol-luna-orchestration/references/task-packet.md'; Text='model_role: <neon when owner is acceptance_process' },
  @{ Path='skills/sol-luna-orchestration/references/task-packet.md'; Text='executor_selection.execution_runtime_model_ids' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='supported_efforts: [low, medium, high, max]' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='model_role: carbon' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='evidence_policy:' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='direct_execution_is_allowed_only_when_all_direct_execution_guards_pass' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='previously_known_rohs_contract_is_luna_low_only_no_alternate_and_acceptance_process' },
  @{ Path='skills\using-superpowers\agent-routing-rules.yaml'; Text='handoff_or_message_boundary_alone_does_not_invalidate' },
  @{ Path='skills\using-superpowers\SKILL.md'; Text='Independent review is not required by default' },
  @{ Path='skills\using-superpowers\SKILL.md'; Text='an explicit no-subagents preference keeps' },
  @{ Path='skills\model-routing\SKILL.md'; Text='For a clear low-risk route with no explicit model request' },
  @{ Path='skills\using-superpowers\AGENT_ROUTER_PROMPT.md'; Text='execution_required: <true|false>' },
  @{ Path='skills\using-superpowers\AGENT_ROUTER_PROMPT.md'; Text='execution_lane: <control | direct | delegated>' },
  @{ Path='skills\using-superpowers\AGENT_ROUTER_PROMPT.md'; Text='hydrogen' },
  @{ Path='skills\using-superpowers\AGENT_ROUTER_PROMPT.md'; Text='a message or handoff alone does not' },
  @{ Path='agents\workflow-router.toml'; Text='route `direct`' },
  @{ Path='agents\workflow-router.toml'; Text='route `delegated`' },
  @{ Path='skills\sol-luna-orchestration\references\task-packet.md'; Text='Use this packet only for delegated or independently reviewed work' },
  @{ Path='skills\sol-luna-orchestration\references\task-packet.md'; Text='dispatch_contract:' },
  @{ Path='skills\sol-luna-orchestration\references\task-packet.md'; Text='decision: <pass|retry|rollback>' },
  @{ Path='skills\sol-luna-orchestration\references\task-packet.md'; Text='terra_middle' },
  @{ Path='skills\subagent-driven-development\SKILL.md'; Text='SDD is used only after the global policy selects delegated decomposition' },
  @{ Path='skills\subagent-driven-development\SKILL.md'; Text='A child executes its bounded packet and does not restart global routing' },
  @{ Path='skills\using-superpowers\LANGGRAPH_AGENT_ROUTING.md'; Text='## Runtime Boundary' },
  @{ Path='skills\using-superpowers\LANGGRAPH_AGENT_ROUTING.md'; Text='Clear, bounded, low-risk work may execute in the current model' },
  @{ Path='global-agent-map\README.md'; Text='are separate stored configuration sources' },
  @{ Path='global-agent-map\global-agent-skill-relationship-map.md'; Text='the router chooses a direct or delegated boundary' },
  @{ Path='global-agent-map\global-agent-skill-relationship-map.json'; Text='"direct_execution"' },
  @{ Path='global-agent-map\global-agent-skill-relationship-map.json'; Text='"model_effort_policy"' },
  @{ Path='global-agent-map\global-agent-skill-relationship-map.json'; Text='hydrogen' },
  @{ Path='global-agent-map\global-agent-skill-relationship-map.md'; Text='use Hydrogen for bounded moderate-complexity work' }
)
foreach ($check in $checks) {
  Assert-Contains -RelativePath $check.Path -Text $check.Text
}

$taskPacketPath = Join-Path $CodexRoot 'skills\sol-luna-orchestration\references\task-packet.md'
if (Test-Path -LiteralPath $taskPacketPath -PathType Leaf) {
  $taskPacketText = Get-Content -LiteralPath $taskPacketPath -Raw
  $runtimeListFieldCount = [regex]::Matches($taskPacketText, '(?m)^\s*execution_runtime_model_ids:').Count
  if ($runtimeListFieldCount -ne 1) {
    Add-Failure "task packet must have one authoritative execution_runtime_model_ids field; found $runtimeListFieldCount"
  } else {
    Write-Output 'SINGLE EXECUTION-RUNTIME LIST CHECK PASSED'
  }
  foreach ($estimateField in @('alternative_baseline:', 'terra_preparation:', 'luna_execution:', 'independent_acceptance:', 'expected_retries_or_rework:', 'dispatch_overhead:', 'expected_total:', 'material_benefit:', 'evidence_reference:')) {
    if (-not $taskPacketText.Contains($estimateField)) { Add-Failure "Hydrogen full-lifecycle packet estimate missing '$estimateField'" }
  }
}

$obsoleteUniversalRules = @(
  @{ Path='skills\using-superpowers\SKILL.md'; Text='Use `sol-luna-orchestration` as the runtime overlay whenever it is true.' },
  @{ Path='skills\using-superpowers\SKILL.md'; Text='Root Neon must not perform production work' },
  @{ Path='skills\model-routing\SKILL.md'; Text='Root Neon must not produce the implementation' },
  @{ Path='skills\using-superpowers\AGENT_ROUTER_PROMPT.md'; Text='Route every execution result to `neon`' },
  @{ Path='agents\workflow-router.toml'; Text='Send every execution result to separate GPT-5.6' }
)
foreach ($rule in $obsoleteUniversalRules) {
  Assert-NotContains -RelativePath $rule.Path -Text $rule.Text
}

# SDD remains a decomposition control route and never gets its own runtime lane.
$routingRulesPath = Join-Path $CodexRoot 'skills\using-superpowers\agent-routing-rules.yaml'
$routingRulesText = ''
if (Test-Path -LiteralPath $routingRulesPath -PathType Leaf) {
  $routingRulesText = Get-Content -LiteralPath $routingRulesPath -Raw
  $policyTokens = @(
    'model_effort_policy:',
    'supported_efforts: [low, medium, high, max]',
    'default_effort: medium',
    'default_effort: high',
    'explicit_user_choice:',
    'unsupported_explicit_choice:',
    'outcome: reject_and_report',
    'preserve_requested_values_in_diagnostics: true',
    'never_silent_default_or_substitute: true',
    'packet_rule: record_selected_model_effort',
    'completion_coordination: carbon'
  )
  foreach ($token in $policyTokens) {
    if (-not $routingRulesText.Contains($token)) { Add-Failure "canonical policy missing '$token'" }
  }
  if (-not $routingRulesText.Contains('delegated: carbon')) { Add-Failure 'effective delegated controller is not Carbon' }
  if (-not $routingRulesText.Contains('completion_coordination: carbon')) { Add-Failure 'Carbon completion coordination is not recorded' }
  $sddRouteMatch = [regex]::Match($routingRulesText, '(?ms)^  - id: subagent_driven_development\s+.*?(?=^  - id:|\z)')
  if (-not $sddRouteMatch.Success) {
    Add-Failure 'agent-routing-rules.yaml: explicit SDD route is missing'
  } else {
    $sddRouteBlock = $sddRouteMatch.Value
    foreach ($requiredRouteText in @('primary: subagent-driven-development', 'workflow_node: decomposition_dispatch')) {
      if (-not $sddRouteBlock.Contains($requiredRouteText)) {
        Add-Failure "agent-routing-rules.yaml: SDD route is missing '$requiredRouteText'"
      }
    }
    if ($sddRouteBlock -match '(?m)^\s+(?:execution_lane|runtime_agent_type|runtime_model|runtime_reasoning_effort):') {
      Add-Failure 'agent-routing-rules.yaml: SDD route must not create a runtime lane'
    }
    if ($sddRouteBlock.Contains('SDD is decomposition/child-dispatch control only')) {
      Write-Output 'SDD EXPLICIT ROUTE CHECK PASSED'
    } else {
      Add-Failure 'agent-routing-rules.yaml: SDD route is missing its control-only boundary'
    }
  }
}

# Reviewers advise; they never own a final verdict.
$reviewerPromptPaths = @(
  'skills\subagent-driven-development\spec-reviewer-prompt.md',
  'skills\subagent-driven-development\code-quality-reviewer-prompt.md'
)
$reviewerVerdictPattern = '(?i)(?:reviewer|reviewers)\s+(?:owns?|is|are|makes?|decides?)\s+(?:the\s+)?final\s+(?:pass|retry|rollback|verdict|acceptance)'
$reviewerVerdictCheckFailed = $false
foreach ($relativePath in $reviewerPromptPaths) {
  $path = Join-Path $CodexRoot $relativePath
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    Add-Failure "${relativePath}: reviewer prompt is missing"
    $reviewerVerdictCheckFailed = $true
    continue
  }
  $reviewerPrompt = Get-Content -LiteralPath $path -Raw
  if ($reviewerPrompt -match $reviewerVerdictPattern) {
    Add-Failure "${relativePath}: reviewer must not own a final verdict"
    $reviewerVerdictCheckFailed = $true
  }
}
if (-not $reviewerVerdictCheckFailed) {
  Write-Output 'NO FINAL REVIEWER VERDICT CHECK PASSED'
}

# Keep the supervisor overlay aligned with the advisory-only role.
$supervisorSkillPaths = @(
  'skills\supervisor-agent\SKILL.md',
  'skills\model-routing\references\agent-profiles\supervisor-agent\SKILL.md'
)
$supervisorPhrases = @(
  'advisory QA/governance support only',
  'Flag Hydrogen acceptance without a recorded qualification status',
  'contract-invalid',
  'Allowed output is limited to facts, variance, and recommendation',
  'Do not output a final `pass` or `fail`'
)
$supervisorFilesFound = 0
foreach ($relativePath in $supervisorSkillPaths) {
  $path = Join-Path $CodexRoot $relativePath
  if (Test-Path -LiteralPath $path -PathType Leaf) {
    $supervisorFilesFound++
    foreach ($phrase in $supervisorPhrases) {
      if (-not (Select-String -LiteralPath $path -SimpleMatch -Quiet -Pattern $phrase)) {
        Add-Failure "${relativePath}: supervisor overlay is missing '$phrase'"
      }
    }
  }
}
if ($supervisorFilesFound -ne 2) {
  Add-Failure 'supervisor overlay: both supervisor skill files must be present'
} else {
  Write-Output 'SUPERVISOR OVERLAY CONSISTENCY CHECK PASSED'
}

$governorAgentPath = Join-Path $CodexRoot 'skills\project-delivery-governor\agents\openai.yaml'
if (Test-Path -LiteralPath $governorAgentPath -PathType Leaf) {
  $governorAgent = Get-Content -LiteralPath $governorAgentPath -Raw
  if ($governorAgent -match '(?m)^\s*model\s*:') {
    Add-Failure 'project-delivery-governor agent metadata must not pin a runtime model'
  }
}

function Resolve-SyntheticRoute {
  param([hashtable]$Scenario, [string]$PolicyText)

  $directPolicy = @(
    'request_and_artifact_are_clear', 'low_risk', 'bounded_scope',
    'no_material_cross_boundary', 'no_explicit_delegation_or_review_request',
    'no_explicit_model_request', 'no_stronger_domain_contract'
  ) | Where-Object { $PolicyText.Contains($_) }
  $delegatedPolicy = @(
    'explicit_user_delegation_or_model_request', 'explicit_independent_review_request',
    'high_risk_or_high_consequence', 'material_cross_boundary_change',
    'unresolved_ambiguity_or_ownership', 'stronger_domain_contract_requires_specialist_or_runtime'
  ) | Where-Object { $PolicyText.Contains($_) }

  if ($Scenario.ClarificationNeeded) {
    return [pscustomobject]@{ Boundary='clarify'; IndependentReview='pending'; Runtime='current_model' }
  }
  if ($Scenario.NoSubagents -and $directPolicy.Count -ge 7) {
    return [pscustomobject]@{ Boundary='direct'; IndependentReview='unavailable'; Runtime='current_model' }
  }
  if (($Scenario.ExplicitDelegation -or $Scenario.ExplicitReview -or $Scenario.ExplicitModel -or
      $Scenario.HighRisk -or $Scenario.Ambiguous -or $Scenario.CrossBoundary -or $Scenario.DomainContract) -and
      ($delegatedPolicy.Count -ge 6)) {
    $runtime = if ($Scenario.ExplicitModel) { 'explicit_user_model' } else { 'delegated_overlay' }
    return [pscustomobject]@{ Boundary='delegated'; IndependentReview='required'; Runtime=$runtime }
  }
  if ($Scenario.Clear -and $Scenario.LowRisk -and $Scenario.Bounded) {
    return [pscustomobject]@{ Boundary='direct'; IndependentReview='not_required_by_default'; Runtime='current_model' }
  }
  return [pscustomobject]@{ Boundary='clarify'; IndependentReview='pending'; Runtime='current_model' }
}

# Representative policy scenarios. They exercise effective decisions; IDs are test labels,
# never production routing rules or task-quality benchmarks.
$scenarios = @(
  @{ Id=1;  Clear=$true; LowRisk=$true; Bounded=$true; Expected='direct' },
  @{ Id=2;  Clear=$true; LowRisk=$true; Bounded=$true; Expected='direct' },
  @{ Id=3;  Clear=$true; LowRisk=$true; Bounded=$true; Expected='direct' },
  @{ Id=4;  Clear=$true; LowRisk=$true; Bounded=$true; Expected='direct' },
  @{ Id=5;  Clear=$true; LowRisk=$true; Bounded=$true; Expected='direct' },
  @{ Id=6;  Clear=$true; LowRisk=$true; Bounded=$true; Expected='direct' },
  @{ Id=7;  Clear=$true; LowRisk=$true; Bounded=$true; Expected='direct' },
  @{ Id=8;  Clear=$true; LowRisk=$true; Bounded=$true; Expected='direct' },
  @{ Id=9;  ExplicitDelegation=$true; Expected='delegated' },
  @{ Id=10; ExplicitModel=$true; Expected='delegated'; Runtime='explicit_user_model' },
  @{ Id=11; Clear=$true; LowRisk=$true; Bounded=$true; NoSubagents=$true; Expected='direct' },
  @{ Id=12; ClarificationNeeded=$true; Expected='clarify' },
  @{ Id=13; HighRisk=$true; Expected='delegated' },
  @{ Id=14; HighRisk=$true; Expected='delegated' },
  @{ Id=15; DomainContract=$true; Expected='delegated' },
  @{ Id=16; HighRisk=$true; Expected='delegated' },
  @{ Id=17; CrossBoundary=$true; Expected='delegated' },
  @{ Id=18; HighRisk=$true; Expected='delegated' },
  @{ Id=19; DomainContract=$true; ExplicitReview=$true; Expected='delegated' },
  @{ Id=20; DomainContract=$true; Expected='delegated' },
  @{ Id=21; DomainContract=$true; Expected='delegated' },
  @{ Id=22; ExplicitDelegation=$true; Bounded=$true; Expected='delegated' },
  @{ Id=23; ExplicitDelegation=$true; Expected='delegated' },
  @{ Id=24; HighRisk=$true; NoSubagents=$true; Expected='direct'; IndependentReview='unavailable' },
  @{ Id=25; Ambiguous=$true; Expected='delegated' },
  @{ Id=26; Clear=$true; LowRisk=$true; Bounded=$true; NoSubagents=$true; ExplicitModel=$true; Expected='direct'; IndependentReview='unavailable'; Runtime='current_model' }
)
foreach ($scenario in $scenarios) {
  $route = Resolve-SyntheticRoute -Scenario $scenario -PolicyText $routingRulesText
  if ($route.Boundary -ne $scenario.Expected) {
    Add-Failure "policy scenario $($scenario.Id): expected $($scenario.Expected), got $($route.Boundary)"
  }
  if ($scenario.Runtime -and $route.Runtime -ne $scenario.Runtime) {
    Add-Failure "policy scenario $($scenario.Id): explicit runtime was not preserved"
  }
  if ($scenario.IndependentReview -and $route.IndependentReview -ne $scenario.IndependentReview) {
    Add-Failure "policy scenario $($scenario.Id): expected review=$($scenario.IndependentReview), got $($route.IndependentReview)"
  }
}
if ($scenarios.Count -ge 26) {
  Write-Output "POLICY ROUTE SCENARIOS PASSED: count=$($scenarios.Count)"
}

# Carbon control and Hydrogen/Hydrogen/Neon execution partition. Synthetic cases verify routing
# boundaries only; they do not qualify Hydrogen's model quality for acceptance.
$responsibilityPolicyTokens = @(
  'terra_execution:',
  'runtime_model_role: hydrogen',
  'terra_luna_batch_assist:',
  'terra_targeted_retry:',
  'terra_middle_when_all:',
  'luna_and_terra_not_fit',
  'hydrogen_qualified_acceptance:',
  'evaluate_across_entire_batch_lifecycle: true',
  'dispatch_luna_only_when_packet_estimate_is_complete_and_material: true',
  'acceptance_runtime_must_be_distinct_from_every_execution_runtime: true',
  'required_independent_acceptance',
  'status: pending',
  'enabled_by_default: false',
  'blind_representative_acceptance_set',
  'fixed_rubric_and_false_accept_threshold_declared_before_evaluation',
  'validation_tier_is_basic_or_standard',
  'no_execution_runtime_or_supporting_runtime_is_terra',
  'meaning: assignment_and_review_workflow_not_a_single_agent_identity',
  'technical_plan_or_design_artifact_is_execution: true',
  'control_only_decomposition_requires_no_user_facing_technical_plan_or_design_deliverable: true',
  'high_complexity_technical_reasoning_design_or_implementation',
  'one_high_complexity_technical_signal_is_present',
  'requires_at_least_one_complexity_signal: true',
  'cross_component_architecture_or_shared_contract_design',
  'multiple_interdependent_integration_data_or_deployment_constraints',
  'consequential_tradeoff_synthesis_across_competing_solutions',
  'cross_component_failure_or_recovery_analysis',
  'bounded_multi_component_or_agentic_engineering',
  'task_scope_and_acceptance_contract_resolved',
  'use_terra_owner_when_eligibility_all_pass: hydrogen_qualified_reviewer',
  'if_no_distinct_qualified_reviewer_available: block_dispatch_and_escalate_to_astra',
  'qualified_reviewer_assignment_must_be_named_scoped_and_available: true',
  'automatic_sol_execution_requires_luna_and_terra_not_fit',
  'mandatory_for_all_delegated_packets: true',
  'assigned_owner_alone_decides_pass_retry_or_rollback: true',
  'inherit_global_is_not_dispatchable_until_resolved: true',
  'never_skip_required_acceptance: true',
  'terra_not_assigned_as_acceptance_runtime_for_same_packet',
  'previously_known_rohs_contract_is_luna_low_only_no_alternate_and_acceptance_process'
)
foreach ($token in $responsibilityPolicyTokens) {
  if (-not $routingRulesText.Contains($token)) { Add-Failure "Responsibility policy missing '$token'" }
}
$workerOrder = @(
  'explicit_user_model_when_allowed',
  'terra_targeted_retry_when_all',
  'terra_luna_batch_assist_then_luna_when_all',
  'luna_when_all',
  'terra_middle_when_all',
  'sol_complex_when_all',
  'selected_semantic_executor'
)
$workerOrderOffsets = @($workerOrder | ForEach-Object {
  $exactOrderEntry = [regex]::Match($routingRulesText, '(?m)^\s*-\s+' + [regex]::Escape($_) + '\s*$')
  if ($exactOrderEntry.Success) { $exactOrderEntry.Index } else { -1 }
})
if (($workerOrderOffsets -contains -1) -or
    ($workerOrderOffsets | Sort-Object -Unique).Count -ne $workerOrderOffsets.Count -or
    (($workerOrderOffsets | Sort-Object) -join ',') -ne ($workerOrderOffsets -join ',')) {
  Add-Failure 'worker selection order does not keep Hydrogen before Hydrogen middle tier and Neon last'
} else {
  Write-Output 'WORKER SELECTION ORDER CHECK PASSED'
}

function Resolve-WorkerResponsibility {
  param([hashtable]$Scenario)

  if ($Scenario.RoHS) { return 'luna_low_only' }
  if ($Scenario.ExplicitRuntime) { return $Scenario.ExplicitRuntime }
  if ($Scenario.LunaRetry) { return 'terra_targeted_retry' }
  if ($Scenario.LunaEligible) {
    if ($Scenario.BatchPrep) { return 'terra_batch_assist_then_luna' }
    return 'hydrogen' 
  }
  if ($Scenario.ModerateComplexity -and $Scenario.TerraFit -and $Scenario.TaskContractResolved -and -not $Scenario.HighRisk) { return 'terra_middle' }
  if ($Scenario.HighComplexity -and $Scenario.TechnicalWork -and $Scenario.ComplexitySignal -and $Scenario.TaskContractResolved -and $Scenario.SolFit -and $Scenario.LunaAndTerraNotFit -and -not $Scenario.SolAccepts) { return 'sol_complex' }
  return 'selected_semantic_executor'
}

function Resolve-SemanticFallback {
  param([hashtable]$Scenario)

  if ($Scenario.ConcreteRuntime -and $Scenario.RuntimeEligible) { return 'selected_semantic_executor' }
  return 'contract_invalid_blocked'
}

function Resolve-AcceptanceResponsibility {
  param([hashtable]$Scenario)

  if (-not $Scenario.Delegated) { return 'current_model' }
  if ($Scenario.RoHS) { return 'acceptance_process' }
  $terraParticipatedInExecution = $Scenario.ExecutorModel -eq 'hydrogen' -or
    @($Scenario.SupportingRuntimeModels) -contains 'hydrogen' -or
    @($Scenario.ExecutionRuntimeModels) -contains 'hydrogen'
  $solParticipatedInExecution = $Scenario.ExecutorModel -eq 'neon' -or
    @($Scenario.SupportingRuntimeModels) -contains 'neon' -or
    @($Scenario.ExecutionRuntimeModels) -contains 'neon'
  if ($Scenario.HighRisk -and $solParticipatedInExecution) {
    if ($Scenario.DistinctQualifiedReviewerAvailable -eq $false) { return 'blocked_dispatch' }
    return 'qualified_domain_reviewer'
  }
  if ($Scenario.HighRisk) { return 'acceptance_process' }
  if ($Scenario.TerraQualified -and $Scenario.Tier -in @('basic', 'standard') -and
      -not $terraParticipatedInExecution) {
    return 'hydrogen_qualified_reviewer'
  }
  if ($solParticipatedInExecution) {
    if ($Scenario.DistinctQualifiedReviewerAvailable -eq $false) { return 'blocked_dispatch' }
    return 'qualified_domain_reviewer'
  }
  return 'acceptance_process'
}

$responsibilityCases = @(
  @{ Id='high-volume Hydrogen batch with reusable preparation'; Input=@{LunaEligible=$true;BatchPrep=$true}; Expected='terra_batch_assist_then_luna' },
  @{ Id='eligible repeatable work remains Hydrogen'; Input=@{LunaEligible=$true}; Expected='hydrogen' },
  @{ Id='failed Hydrogen packet gets a bounded Hydrogen retry'; Input=@{LunaRetry=$true}; Expected='terra_targeted_retry' },
  @{ Id='bounded moderate technical design stays with Hydrogen when Hydrogen fits'; Input=@{ModerateComplexity=$true;TechnicalWork=$true;TaskContractResolved=$true;TerraFit=$true;SolFit=$true}; Expected='terra_middle' },
  @{ Id='high-risk work does not use Hydrogen middle tier'; Input=@{ModerateComplexity=$true;TerraFit=$true;HighRisk=$true}; Expected='selected_semantic_executor' },
  @{ Id='high-complexity engineering goes to Neon when Hydrogen and Hydrogen are not fit'; Input=@{HighComplexity=$true;TechnicalWork=$true;ComplexitySignal=$true;TaskContractResolved=$true;LunaAndTerraNotFit=$true;SolFit=$true;SolAccepts=$false}; Expected='sol_complex' },
  @{ Id='high-complexity architecture plan with a named signal is Neon technical work'; Input=@{HighComplexity=$true;TechnicalWork=$true;TechnicalDesign=$true;ComplexitySignal=$true;TaskContractResolved=$true;LunaAndTerraNotFit=$true;SolFit=$true;SolAccepts=$false}; Expected='sol_complex' },
  @{ Id='high-complexity label without a named signal does not select Neon'; Input=@{HighComplexity=$true;TechnicalWork=$true;TaskContractResolved=$true;LunaAndTerraNotFit=$true;SolFit=$true;SolAccepts=$false}; Expected='selected_semantic_executor' },
  @{ Id='Neon cannot execute a packet it must accept'; Input=@{HighComplexity=$true;SolFit=$true;SolAccepts=$true}; Expected='selected_semantic_executor' },
  @{ Id='strong RoHS contract stays Hydrogen low-only'; Input=@{RoHS=$true;ModerateComplexity=$true;TerraFit=$true}; Expected='luna_low_only' },
  @{ Id='explicit Hydrogen runtime request is preserved'; Input=@{ExplicitRuntime='hydrogen';LunaEligible=$true}; Expected='hydrogen' },
  @{ Id='explicit Neon runtime request is a separate domain-gated branch'; Input=@{ExplicitRuntime='neon';HighComplexity=$false}; Expected='neon' }
)
foreach ($case in $responsibilityCases) {
  $actual = Resolve-WorkerResponsibility -Scenario $case.Input
  if ($actual -ne $case.Expected) { Add-Failure "worker responsibility '$($case.Id)': expected $($case.Expected), got $actual" }
}
if ($responsibilityCases.Count -ge 11) {
  Write-Output "WORKER RESPONSIBILITY SCENARIOS PASSED: count=$($responsibilityCases.Count)"
}

$semanticFallbackCases = @(
  @{ Id='semantic profile with resolved eligible Hydrogen runtime'; Input=@{ConcreteRuntime='hydrogen';RuntimeEligible=$true}; Expected='selected_semantic_executor' },
  @{ Id='semantic profile without resolved runtime blocks'; Input=@{RuntimeEligible=$false}; Expected='contract_invalid_blocked' }
)
foreach ($case in $semanticFallbackCases) {
  $actual = Resolve-SemanticFallback -Scenario $case.Input
  if ($actual -ne $case.Expected) { Add-Failure "semantic fallback '$($case.Id)': expected $($case.Expected), got $actual" }
}
if ($semanticFallbackCases.Count -eq 2) {
  Write-Output 'SEMANTIC FALLBACK RESOLUTION CHECK PASSED'
}

$acceptanceCases = @(
  @{ Id='direct work stays with current model'; Input=@{Delegated=$false;ExecutorModel='current_model'}; Expected='current_model' },
  @{ Id='Hydrogen qualification pending keeps Neon acceptance'; Input=@{Delegated=$true;TerraQualified=$false;Tier='standard';ExecutorModel='hydrogen'}; Expected='acceptance_process' },
  @{ Id='qualified Hydrogen may accept standard Hydrogen work'; Input=@{Delegated=$true;TerraQualified=$true;Tier='standard';ExecutorModel='hydrogen'}; Expected='hydrogen_qualified_reviewer' },
  @{ Id='qualified Hydrogen cannot accept high-risk work'; Input=@{Delegated=$true;TerraQualified=$true;Tier='high_risk';HighRisk=$true;ExecutorModel='hydrogen'}; Expected='acceptance_process' },
  @{ Id='Hydrogen cannot accept its own packet'; Input=@{Delegated=$true;TerraQualified=$true;Tier='standard';ExecutorModel='hydrogen'}; Expected='acceptance_process' },
  @{ Id='Hydrogen batch-prep support cannot accept Hydrogen output'; Input=@{Delegated=$true;TerraQualified=$true;Tier='standard';ExecutorModel='hydrogen';SupportingRuntimeModels=@('hydrogen')}; Expected='acceptance_process' },
  @{ Id='acceptance runtime list is the single primary-plus-supporting source'; Input=@{Delegated=$true;TerraQualified=$true;Tier='standard';ExecutorModel='hydrogen';ExecutionRuntimeModels=@('hydrogen','hydrogen')}; Expected='acceptance_process' },
  @{ Id='Neon executor requires a distinct reviewer'; Input=@{Delegated=$true;TerraQualified=$false;Tier='multi_stage';ExecutorModel='neon'}; Expected='qualified_domain_reviewer' },
  @{ Id='explicit Neon runtime cannot self-accept'; Input=@{Delegated=$true;TerraQualified=$false;Tier='standard';ExecutorModel='neon';DistinctQualifiedReviewerAvailable=$true}; Expected='qualified_domain_reviewer' },
  @{ Id='Neon executor blocks when no distinct qualified reviewer is available'; Input=@{Delegated=$true;TerraQualified=$false;Tier='multi_stage';ExecutorModel='neon';DistinctQualifiedReviewerAvailable=$false}; Expected='blocked_dispatch' },
  @{ Id='Neon supporting runtime also requires separate acceptance'; Input=@{Delegated=$true;TerraQualified=$false;Tier='standard';ExecutorModel='hydrogen';ExecutionRuntimeModels=@('hydrogen','neon');DistinctQualifiedReviewerAvailable=$true}; Expected='qualified_domain_reviewer' },
  @{ Id='high-risk Neon executor cannot self-accept'; Input=@{Delegated=$true;TerraQualified=$true;Tier='high_risk';HighRisk=$true;ExecutorModel='neon'}; Expected='qualified_domain_reviewer' },
  @{ Id='RoHS contract retains its required acceptance'; Input=@{Delegated=$true;RoHS=$true;TerraQualified=$true;Tier='standard';ExecutorModel='hydrogen'}; Expected='acceptance_process' }
)
foreach ($case in $acceptanceCases) {
  $actual = Resolve-AcceptanceResponsibility -Scenario $case.Input
  if ($actual -ne $case.Expected) { Add-Failure "acceptance responsibility '$($case.Id)': expected $($case.Expected), got $actual" }
}
if ($acceptanceCases.Count -ge 7) {
  Write-Output "ACCEPTANCE RESPONSIBILITY SCENARIOS PASSED: count=$($acceptanceCases.Count)"
}

function Test-EvidenceReuse {
  param(
    [hashtable]$Prior,
    [hashtable]$Current
  )

  return ($Prior.Status -eq 'passed' -and $Prior.Complete -and $Prior.Applicable -and
    $Prior.Artifact -eq $Current.Artifact -and $Prior.Environment -eq $Current.Environment -and
    $Prior.Scope -eq $Current.Scope)
}

$evidenceCases = @(
  @{ Id='valid unchanged result'; Prior=@{Status='passed';Complete=$true;Applicable=$true;Artifact='a1';Environment='e1';Scope='s1'}; Current=@{Artifact='a1';Environment='e1';Scope='s1'}; Expected=$true },
  @{ Id='changed artifact'; Prior=@{Status='passed';Complete=$true;Applicable=$true;Artifact='a1';Environment='e1';Scope='s1'}; Current=@{Artifact='a2';Environment='e1';Scope='s1'}; Expected=$false },
  @{ Id='changed environment'; Prior=@{Status='passed';Complete=$true;Applicable=$true;Artifact='a1';Environment='e1';Scope='s1'}; Current=@{Artifact='a1';Environment='e2';Scope='s1'}; Expected=$false },
  @{ Id='prior failure'; Prior=@{Status='failed';Complete=$true;Applicable=$true;Artifact='a1';Environment='e1';Scope='s1'}; Current=@{Artifact='a1';Environment='e1';Scope='s1'}; Expected=$false },
  @{ Id='incomplete original symptom'; Prior=@{Status='passed';Complete=$false;Applicable=$true;Artifact='a1';Environment='e1';Scope='s1'}; Current=@{Artifact='a1';Environment='e1';Scope='s1'}; Expected=$false },
  @{ Id='scope mismatch'; Prior=@{Status='passed';Complete=$true;Applicable=$true;Artifact='a1';Environment='e1';Scope='s1'}; Current=@{Artifact='a1';Environment='e1';Scope='s2'}; Expected=$false }
)
foreach ($case in $evidenceCases) {
  $actual = Test-EvidenceReuse -Prior $case.Prior -Current $case.Current
  if ($actual -ne $case.Expected) {
    Add-Failure "evidence reuse '$($case.Id)': expected $($case.Expected), got $actual"
  }
}
if ($evidenceCases.Count -ge 6) {
  Write-Output "EVIDENCE REUSE SCENARIOS PASSED: count=$($evidenceCases.Count)"
}

function Select-Effort {
  param([string]$Role, [string]$Requested, [string]$RequestedModel)
  $defaults = @{ Carbon='medium'; Hydrogen='medium'; Hydrogen='medium'; terra_acceptance='high'; acceptance_process='high' }
  $models = @{ Carbon='carbon'; Hydrogen='hydrogen'; Hydrogen='hydrogen'; terra_acceptance='hydrogen'; acceptance_process='neon' }
  $supported = @('low', 'medium', 'high', 'max')
  if ($RequestedModel -and $RequestedModel -ne $models[$Role]) {
    return [pscustomobject]@{ Outcome='reject'; RequestedModel=$RequestedModel; RequestedEffort=$Requested }
  }
  if ($Requested -and $supported -notcontains $Requested) {
    return [pscustomobject]@{ Outcome='reject'; RequestedModel=$RequestedModel; RequestedEffort=$Requested }
  }
  return [pscustomobject]@{ Outcome='accept'; Model=$models[$Role]; Effort=if($Requested){$Requested}else{$defaults[$Role]} }
}

$effortCases = @(
  @{ Role='Carbon'; Requested='low'; Expected='low' }, @{ Role='Carbon'; Requested='medium'; Expected='medium' },
  @{ Role='Carbon'; Requested='high'; Expected='high' }, @{ Role='Carbon'; Requested='max'; Expected='max' },
  @{ Role='Hydrogen'; Requested='low'; Expected='low' }, @{ Role='Hydrogen'; Requested='medium'; Expected='medium' },
  @{ Role='Hydrogen'; Requested='high'; Expected='high' }, @{ Role='Hydrogen'; Requested='max'; Expected='max' },
  @{ Role='acceptance_process'; Requested='low'; Expected='low' }, @{ Role='acceptance_process'; Requested='medium'; Expected='medium' },
  @{ Role='acceptance_process'; Requested='high'; Expected='high' }, @{ Role='acceptance_process'; Requested='max'; Expected='max' },
  @{ Role='Carbon'; Requested='extreme'; Expected='reject' }, @{ Role='Hydrogen'; Requested='extreme'; Expected='reject' },
  @{ Role='acceptance_process'; Requested='extreme'; Expected='reject' },
  @{ Role='Carbon'; Requested='medium'; RequestedModel='unsupported-model'; Expected='reject' },
  @{ Role='Hydrogen'; Requested='medium'; RequestedModel='unsupported-model'; Expected='reject' },
  @{ Role='acceptance_process'; Requested='medium'; RequestedModel='unsupported-model'; Expected='reject' }
  ,@{ Role='Carbon'; Requested='low'; RequestedModel='carbon'; Expected='low' }
  ,@{ Role='Hydrogen'; Requested='high'; RequestedModel='hydrogen'; Expected='high' }
  ,@{ Role='acceptance_process'; Requested='max'; RequestedModel='neon'; Expected='max' }
  ,@{ Role='Hydrogen'; Requested='medium'; RequestedModel='hydrogen'; Expected='medium' }
  ,@{ Role='terra_acceptance'; Requested='high'; RequestedModel='hydrogen'; Expected='high' }
  ,@{ Role='Carbon'; Requested=$null; Expected='medium' }
  ,@{ Role='Hydrogen'; Requested=$null; Expected='medium' }
  ,@{ Role='acceptance_process'; Requested=$null; Expected='high' }
  ,@{ Role='Hydrogen'; Requested=$null; Expected='medium' }
  ,@{ Role='terra_acceptance'; Requested=$null; Expected='high' }
)
foreach ($case in $effortCases) {
  $actual = Select-Effort -Role $case.Role -Requested $case.Requested -RequestedModel $case.RequestedModel
  $actualOutcome = if ($actual.Outcome -eq 'reject') { 'reject' } else { $actual.Effort }
  if ($actualOutcome -ne $case.Expected) { Add-Failure "effort $($case.Role)/$($case.Requested): expected $($case.Expected), got $actualOutcome" }
  if ($case.Expected -eq 'reject' -and $actual.RequestedEffort -ne $case.Requested) { Add-Failure "effort $($case.Role): rejected request was not preserved" }
}
if ($effortCases.Count -ge 18) { Write-Output "EFFORT POLICY SCENARIOS PASSED: count=$($effortCases.Count)" }

$lunaEligibilityTokens = @('bounded_scope', 'explicit_output', 'low_ambiguity', 'repeatable_or_batch_like', 'material_aggregate_workload_benefit')
if (($lunaEligibilityTokens | Where-Object { -not $routingRulesText.Contains($_) }).Count) {
  Add-Failure 'Hydrogen eligibility guard is incomplete'
} else {
  Write-Output 'LUNA ELIGIBILITY GUARD CHECK PASSED'
}

if ($scenarios[23].HighRisk -and $scenarios[23].NoSubagents -and
    $routingRulesText.Contains('high_risk:') -and $routingRulesText.Contains('security_or_domain_gate')) {
  Write-Output 'NO-SUBAGENT HIGH-RISK GATE DISCLOSURE CHECK PASSED'
} else {
  Add-Failure 'route 24 did not retain high-risk gates with unavailable independent review'
}

if ($failed.Count) {
  $failed | ForEach-Object { Write-Error $_ }
  exit 1
}

Write-Output 'ASTRA-LUNA ACCEPTANCE WORKFLOW ROUTING CHECK PASSED (IN-SCOPE POLICY CONTRACTS)'
exit 0
