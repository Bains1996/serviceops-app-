import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/agentic_workflow_provider.dart';

class AgenticWorkflowScreen extends StatefulWidget {
  const AgenticWorkflowScreen({super.key});

  @override
  State<AgenticWorkflowScreen> createState() => _AgenticWorkflowScreenState();
}

class _AgenticWorkflowScreenState extends State<AgenticWorkflowScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildSchedulerStatus(),
                    const SizedBox(height: 20),
                    _buildAgentGrid(),
                    const SizedBox(height: 20),
                    _buildExecutionHistory(),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Agentic AI',
                style: GoogleFonts.outfit(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Autonomous dispatch agents',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ).animate()
            .fadeIn(duration: 600.ms)
            .slideX(begin: -0.2, end: 0),
          
          // Run cycle button
          Container(
            height: 44,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accentCyan.withOpacity(0.3),
                  blurRadius: 8,
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () {
                context.read<AgenticWorkflowProvider>().runFullCycleWithContext(
                  companyId: 'default',
                  userId: 'dispatcher',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.play_arrow, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    'Run Cycle',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ).animate()
            .fadeIn(duration: 600.ms, delay: 100.ms),
        ],
      ),
    );
  }

  Widget _buildSchedulerStatus() {
    return Consumer<AgenticWorkflowProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.surfaceGlassBorder),
          ),
          child: Row(
            children: [
              // Status indicator
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: provider.isSchedulerRunning
                      ? AppTheme.success.withOpacity(0.15)
                      : AppTheme.surfaceDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: provider.isSchedulerRunning
                        ? AppTheme.success.withOpacity(0.3)
                        : AppTheme.surfaceGlassBorder,
                  ),
                ),
                child: Icon(
                  provider.isSchedulerRunning ? Icons.auto_awesome : Icons.pause,
                  color: provider.isSchedulerRunning
                      ? AppTheme.success
                      : AppTheme.textMuted,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Scheduler',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      provider.isSchedulerRunning
                          ? 'Running - Checking every 5 minutes'
                          : 'Paused',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: provider.isSchedulerRunning
                            ? AppTheme.success
                            : AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              // Toggle
              Switch(
                value: provider.isSchedulerRunning,
                onChanged: (value) {
                  if (value) {
                    provider.startScheduler();
                  } else {
                    provider.stopScheduler();
                  }
                },
                activeColor: AppTheme.success,
                activeTrackColor: AppTheme.success.withOpacity(0.3),
                inactiveTrackColor: AppTheme.surfaceDark,
              ),
            ],
          ),
        ).animate()
          .fadeIn(delay: 200.ms)
          .slideY(begin: 0.2, end: 0);
      },
    );
  }

  Widget _buildAgentGrid() {
    final agents = [
      _AgentInfo(
        'Dispatch Orchestrator',
        'Assigns loads to drivers',
        Icons.route,
        AppTheme.accentCyan,
      ),
      _AgentInfo(
        'Exception Handler',
        'Detects delays & issues',
        Icons.warning_amber,
        AppTheme.warning,
      ),
      _AgentInfo(
        'Capacity Optimizer',
        'Maximizes fleet utilization',
        Icons.speed,
        AppTheme.accentPurple,
      ),
      _AgentInfo(
        'Billing Readiness',
        'Ensures POD completeness',
        Icons.receipt_long,
        AppTheme.success,
      ),
      _AgentInfo(
        'Compliance Monitor',
        'Tracks HOS & violations',
        Icons.shield,
        AppTheme.error,
      ),
      _AgentInfo(
        'Communication',
        'Automated driver check-ins',
        Icons.chat_bubble,
        AppTheme.accentAmber,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.4,
      ),
      itemCount: agents.length,
      itemBuilder: (context, index) {
        return _buildAgentCard(agents[index], index);
      },
    );
  }

  Widget _buildAgentCard(_AgentInfo agent, int index) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceGlassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: agent.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(agent.icon, color: agent.color, size: 22),
              ),
              // Pulse indicator
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: AppTheme.success,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.success.withOpacity(0.5),
                      blurRadius: 6,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            agent.name,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            agent.description,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppTheme.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    ).animate()
      .fadeIn(delay: Duration(milliseconds: 100 * index))
      .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1));
  }

  Widget _buildExecutionHistory() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceGlassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Executions',
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          _buildExecutionItem(
            agent: 'Dispatch Orchestrator',
            action: 'Assigned LD-042 to Raj Singh',
            duration: '1.2s',
            success: true,
            time: '2m ago',
          ),
          const Divider(color: AppTheme.surfaceGlassBorder),
          _buildExecutionItem(
            agent: 'Exception Handler',
            action: 'Detected delay for Gurpreet Gill',
            duration: '0.8s',
            success: true,
            time: '5m ago',
          ),
          const Divider(color: AppTheme.surfaceGlassBorder),
          _buildExecutionItem(
            agent: 'Communication',
            action: 'Sent check-in to 3 drivers',
            duration: '2.1s',
            success: true,
            time: '10m ago',
          ),
        ],
      ),
    ).animate()
      .fadeIn(delay: 500.ms)
      .slideY(begin: 0.2, end: 0);
  }

  Widget _buildExecutionItem({
    required String agent,
    required String action,
    required String duration,
    required bool success,
    required String time,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: success ? AppTheme.success : AppTheme.error,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  agent,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  action,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                duration,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 12,
                  color: AppTheme.accentCyan,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                time,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AgentInfo {
  final String name;
  final String description;
  final IconData icon;
  final Color color;

  _AgentInfo(this.name, this.description, this.icon, this.color);
}
