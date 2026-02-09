import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SolutionDetailsScreen extends StatefulWidget {
  const SolutionDetailsScreen({super.key});

  @override
  State<SolutionDetailsScreen> createState() => _SolutionDetailsScreenState();
}

class _SolutionDetailsScreenState extends State<SolutionDetailsScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showTitle = false;
  bool _isProblemExpanded = true;
  bool _isFailedExpanded = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.offset > 60 && !_showTitle) {
        setState(() => _showTitle = true);
      } else if (_scrollController.offset <= 60 && _showTitle) {
        setState(() => _showTitle = false);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101f22),
      body: Column(
        children: [
          // Sticky Header
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF101f22).withValues(alpha: 0.95),
              border: const Border(
                bottom: BorderSide(
                  color: Color(0xFF334155),
                  width: 0.5,
                ),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    AnimatedOpacity(
                      opacity: _showTitle ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: const Text(
                        'Solution Details',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.more_horiz,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Main Content
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Headline & Meta
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fixing Async Waterfall in Node.js',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF25d1f4).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFF25d1f4).withValues(alpha: 0.2),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.autorenew,
                                    color: Color(0xFF25d1f4),
                                    size: 14,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'USED 42 TIMES',
                                    style: TextStyle(
                                      color: const Color(0xFF25d1f4),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              'Updated 2d ago',
                              style: TextStyle(
                                color: const Color(0xFF9cb5ba),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildTag('Node.js', hasIndicator: true),
                            _buildTag('Performance'),
                            _buildTag('Async'),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Context Accordions
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _buildAccordion(
                          icon: Icons.warning,
                          iconColor: const Color(0xFFf97316),
                          title: 'Problem Context',
                          isExpanded: _isProblemExpanded,
                          onTap: () => setState(() => _isProblemExpanded = !_isProblemExpanded),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  color: Color(0xFF9cb5ba),
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                                children: [
                                  TextSpan(text: 'Processing items sequentially with '),
                                  TextSpan(
                                    text: 'await',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      backgroundColor: Color(0xFF0d1617),
                                      color: Color(0xFFef4444),
                                    ),
                                  ),
                                  TextSpan(text: ' inside a '),
                                  TextSpan(
                                    text: 'for...of',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      backgroundColor: Color(0xFF0d1617),
                                      color: Color(0xFFef4444),
                                    ),
                                  ),
                                  TextSpan(
                                      text:
                                          ' loop is causing significant latency. The API takes 500ms per item, leading to a 5s total time for 10 items.'),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildAccordion(
                          icon: Icons.cancel,
                          iconColor: const Color(0xFFef4444),
                          title: 'Failed Attempts',
                          isExpanded: _isFailedExpanded,
                          onTap: () => setState(() => _isFailedExpanded = !_isFailedExpanded),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: Color(0xFF334155),
                                  width: 0.5,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildBulletPoint(
                                    'Using forEach with async callback (doesn\'t wait).'),
                                const SizedBox(height: 8),
                                _buildBulletPoint(
                                    'Traditional for loop (still sequential).'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Final Solution Code Block
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Color(0xFF25d1f4),
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Final Solution',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              'JavaScript',
                              style: TextStyle(
                                color: const Color(0xFF64748b),
                                fontSize: 12,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildCodeBlock(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Similar Solutions
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Similar Solutions',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'View All',
                              style: TextStyle(
                                color: const Color(0xFF25d1f4),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 160,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          children: [
                            _buildSimilarCard(
                              icon: Icons.storage,
                              iconColor: const Color(0xFF3b82f6),
                              language: 'SQL',
                              title: 'Optimizing Postgres Connections',
                              description:
                                  'Using connection pooling to reduce handshake overhead.',
                              views: '1.2k',
                            ),
                            const SizedBox(width: 16),
                            _buildSimilarCard(
                              icon: Icons.data_object,
                              iconColor: const Color(0xFFa855f7),
                              language: 'React',
                              title: 'Preventing re-renders in Lists',
                              description:
                                  'Implementing React.memo correctly for complex child components.',
                              views: '843',
                            ),
                            const SizedBox(width: 16),
                            _buildSimilarCard(
                              icon: Icons.terminal,
                              iconColor: const Color(0xFF22c55e),
                              language: 'Bash',
                              title: 'Parallel Curl Requests',
                              description:
                                  'Using xargs to multithread curl requests in CLI.',
                              views: '256',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String label, {bool hasIndicator = false}) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF283639),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasIndicator) ...[
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFF6cc24a),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFe2e8f0),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccordion({
    required IconData icon,
    required Color iconColor,
    required String title,
    required bool isExpanded,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF162629),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Row(
                  children: [
                    Icon(icon, color: iconColor, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: const Icon(
                        Icons.expand_more,
                        color: Color(0xFF64748b),
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isExpanded) child,
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Icon(
            Icons.circle,
            size: 6,
            color: Color(0xFF9cb5ba),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFF9cb5ba),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCodeBlock() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0d1617),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF25d1f4).withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF25d1f4).withValues(alpha: 0.1),
            blurRadius: 20,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          // Code actions
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildCodeAction(Icons.content_copy, 'Copy', () {
                  Clipboard.setData(const ClipboardData(
                    text:
                        'const processItems = async (items) => {\n  // Use Promise.all for concurrency\n  const results = await Promise.all(\n    items.map(async (item) => {\n      try {\n        return await dbCall(item.id);\n      } catch (error) {\n        console.error(`Error \${item.id}`);\n        return null;\n      }\n    })\n  );\n\n  return results.filter(Boolean);\n};',
                  ));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Code copied to clipboard')),
                  );
                }),
                const SizedBox(width: 8),
                _buildCodeAction(Icons.ios_share, 'Share', () {}),
              ],
            ),
          ),
          // Code content
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Container(
              constraints: const BoxConstraints(maxHeight: 400),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Line numbers
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    decoration: BoxDecoration(
                      border: Border(
                        right: BorderSide(
                          color: const Color(0xFF283639),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(
                        16,
                        (index) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: const Color(0xFF475569),
                              fontSize: 13,
                              fontFamily: 'monospace',
                              height: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Code
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCodeLine([
                          _CodeSpan('const', color: const Color(0xFFc792ea)),
                          _CodeSpan(' '),
                          _CodeSpan('processItems', color: const Color(0xFF82aaff)),
                          _CodeSpan(' = '),
                          _CodeSpan('async', color: const Color(0xFFc792ea)),
                          _CodeSpan(' ('),
                          _CodeSpan('items', color: const Color(0xFF25d1f4)),
                          _CodeSpan(') => {'),
                        ]),
                        _buildCodeLine([
                          _CodeSpan('  '),
                          _CodeSpan('// Use Promise.all for concurrency',
                              color: const Color(0xFF546e7a)),
                        ]),
                        _buildCodeLine([
                          _CodeSpan('  '),
                          _CodeSpan('const', color: const Color(0xFFc792ea)),
                          _CodeSpan(' '),
                          _CodeSpan('results', color: const Color(0xFF25d1f4)),
                          _CodeSpan(' = '),
                          _CodeSpan('await', color: const Color(0xFFc792ea)),
                          _CodeSpan(' Promise.'),
                          _CodeSpan('all', color: const Color(0xFF82aaff)),
                          _CodeSpan('('),
                        ]),
                        _buildCodeLine([
                          _CodeSpan('    '),
                          _CodeSpan('items', color: const Color(0xFF25d1f4)),
                          _CodeSpan('.'),
                          _CodeSpan('map', color: const Color(0xFF82aaff)),
                          _CodeSpan('('),
                          _CodeSpan('async', color: const Color(0xFFc792ea)),
                          _CodeSpan(' ('),
                          _CodeSpan('item', color: const Color(0xFF25d1f4)),
                          _CodeSpan(') => {'),
                        ]),
                        _buildCodeLine([
                          _CodeSpan('      '),
                          _CodeSpan('try', color: const Color(0xFFc792ea)),
                          _CodeSpan(' {'),
                        ]),
                        _buildCodeLine([
                          _CodeSpan('        '),
                          _CodeSpan('return', color: const Color(0xFFc792ea)),
                          _CodeSpan(' '),
                          _CodeSpan('await', color: const Color(0xFFc792ea)),
                          _CodeSpan(' '),
                          _CodeSpan('dbCall', color: const Color(0xFF82aaff)),
                          _CodeSpan('('),
                          _CodeSpan('item', color: const Color(0xFF25d1f4)),
                          _CodeSpan('.id);'),
                        ]),
                        _buildCodeLine([
                          _CodeSpan('      } '),
                          _CodeSpan('catch', color: const Color(0xFFc792ea)),
                          _CodeSpan(' ('),
                          _CodeSpan('error', color: const Color(0xFF25d1f4)),
                          _CodeSpan(') {'),
                        ]),
                        _buildCodeLine([
                          _CodeSpan('        console.'),
                          _CodeSpan('error', color: const Color(0xFF82aaff)),
                          _CodeSpan('('),
                          _CodeSpan('`Error \${item.id}`',
                              color: const Color(0xFFc3e88d)),
                          _CodeSpan(');'),
                        ]),
                        _buildCodeLine([
                          _CodeSpan('        '),
                          _CodeSpan('return', color: const Color(0xFFc792ea)),
                          _CodeSpan(' '),
                          _CodeSpan('null', color: const Color(0xFFc792ea)),
                          _CodeSpan(';'),
                        ]),
                        _buildCodeLine([_CodeSpan('      }')]),
                        _buildCodeLine([_CodeSpan('    })')]),
                        _buildCodeLine([_CodeSpan('  );')]),
                        _buildCodeLine([_CodeSpan('')]),
                        _buildCodeLine([
                          _CodeSpan('  '),
                          _CodeSpan('return', color: const Color(0xFFc792ea)),
                          _CodeSpan(' '),
                          _CodeSpan('results', color: const Color(0xFF25d1f4)),
                          _CodeSpan('.'),
                          _CodeSpan('filter', color: const Color(0xFF82aaff)),
                          _CodeSpan('(Boolean);'),
                        ]),
                        _buildCodeLine([_CodeSpan('};')]),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Gradient footer
          Container(
            height: 4,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  const Color(0xFF25d1f4).withValues(alpha: 0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeAction(IconData icon, String tooltip, VoidCallback onTap) {
    return Material(
      color: Colors.white.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 18,
            color: const Color(0xFF94a3b8),
          ),
        ),
      ),
    );
  }

  Widget _buildCodeLine(List<_CodeSpan> spans) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 13,
            fontFamily: 'monospace',
            height: 1.5,
            color: Color(0xFFe2e8f0),
          ),
          children: spans.map((span) => span.toTextSpan()).toList(),
        ),
      ),
    );
  }

  Widget _buildSimilarCard({
    required IconData icon,
    required Color iconColor,
    required String language,
    required String title,
    required String description,
    required String views,
  }) {
    return Container(
      width: 240,
      height: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF162629),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  language,
                  style: TextStyle(
                    color: const Color(0xFF64748b),
                    fontSize: 10,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Flexible(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 6),
          Flexible(
            child: Text(
              description,
              style: const TextStyle(
                color: Color(0xFF64748b),
                fontSize: 11,
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              const Icon(
                Icons.visibility,
                size: 12,
                color: Color(0xFF64748b),
              ),
              const SizedBox(width: 4),
              Text(
                views,
                style: const TextStyle(
                  color: Color(0xFF64748b),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CodeSpan {
  final String text;
  final Color? color;

  _CodeSpan(this.text, {this.color});

  TextSpan toTextSpan() {
    return TextSpan(
      text: text,
      style: color != null ? TextStyle(color: color) : null,
    );
  }
}
