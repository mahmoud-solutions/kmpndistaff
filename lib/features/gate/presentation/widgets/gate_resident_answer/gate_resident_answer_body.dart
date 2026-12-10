import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../domain/entities/gate_fact_entity.dart';
import '../../../domain/entities/gate_resident_answer.dart';
import '../../../domain/entities/gate_visit_request_entity.dart';
import '../gate_shared/gate_person_facts_card_widget.dart';
import 'gate_resident_answer_hero_widget.dart';

class GateResidentAnswerBody extends StatelessWidget {
  const GateResidentAnswerBody(
      {super.key,
      required this.answer,
      required this.request,
      required this.facts});

  final GateResidentAnswer answer;
  final GateVisitRequestEntity request;
  final List<GateFactEntity> facts;

  @override
  Widget build(BuildContext context) {
    final showsVisitor = answer == GateResidentAnswer.approved;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GateResidentAnswerHeroWidget(
            answer: answer,
            residentName: request.residentName,
            visitorName: request.visitorName,
          ),
          Gap.h12,
          GatePersonFactsCardWidget(
            letter: showsVisitor ? request.visitorLetter : null,
            name: showsVisitor ? request.visitorName : null,
            line: showsVisitor ? request.visitorLine : null,
            facts: facts,
          ),
        ],
      ),
    );
  }
}
