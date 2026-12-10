import 'package:flutter_test/flutter_test.dart';
import 'package:kmpndi_staff/features/gate/data/models/gate_rows_model.dart';

void main() {
  test('reads the shape inside_now_counts returns', () {
    final counts = GateRowsModel.insideCounts({
      'visitors': 3,
      'workers': 2,
      'cars': 1,
      'deliveries': 4,
      'total': 10,
      'over_time': 2,
      'over_time_list': [
        {'category': 'visitors', 'label': 'Omar'},
      ],
    });

    expect(counts.visitors, 3);
    expect(counts.workers, 2);
    expect(counts.cars, 1);
    expect(counts.deliveries, 4);
    expect(counts.total, 10);
    expect(counts.late, 2);
  });

  test('no answer gives zeros', () {
    expect(GateRowsModel.insideCounts(null).total, 0);
  });
}
