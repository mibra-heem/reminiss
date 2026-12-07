import 'package:intl/intl.dart';

extension DatetimeExtension on DateTime {
  String get timePeriodFormat {
    final datetime = this;
    final formattedTime = DateFormat('hh:mm a').format(datetime);
    return formattedTime;
  }

  String get dateFormat {
    final datetime = this;
    final formattedTime = DateFormat('d MMMM yyyy').format(datetime);
    return formattedTime;
  }

  String get monthName {
    final month = this.month;

    switch(month){
      case 1:
      return 'Jan';
      case 2:
      return 'Feb';
      case 3:
      return 'Mar';
      case 4:
      return 'Apr';
      case 5:
      return 'May';
      case 6:
      return 'Jun';
      case 7:
      return 'Jul';
      case 8:
      return 'Aug';
      case 9:
      return 'Sep';
      case 10:
      return 'Oct';
      case 11:
      return 'Nov';
      case 12:
      return 'Dec';
      default:
      return '';
    }
  }

  String get relativeDayLabel  {
    final now = DateTime.now();
    final messageDate = DateTime(year, month, day);
    final nowDate = DateTime(now.year, now.month, now.day);

    final difference = nowDate.difference(messageDate).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if(difference < 7) {
      return weekdayName;
    }else {
      return dateFormat;
    }
  }

  String get weekdayName {
    const weekdays = [
      '',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return weekdays[weekday];
  }

  String get lastTimeFormat {
    final now = DateTime.now();
    final messageDate = DateTime(year, month, day);
    final nowDate = DateTime(now.year, now.month, now.day);

    final difference = nowDate.difference(messageDate).inDays;

    if (difference == 0) {
      return timePeriodFormat;
    } else if (difference == 1) {
      return 'Yesterday';
    } else {
      return dateFormat;
    }
  }
}
