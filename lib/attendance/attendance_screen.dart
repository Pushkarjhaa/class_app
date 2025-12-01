import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'attendance_bloc.dart';
import 'attendance_event.dart';
import 'attendance_state.dart';
import 'attendance_repository.dart';

class AttendanceScreen extends StatelessWidget {
  final String className;

  const AttendanceScreen({super.key, required this.className});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AttendanceBloc(AttendanceRepository())..add(LoadStudents()),
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text("Attendance - $className")),
          body: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.03),
                child: TextField(
                  onChanged: (v) {
                    context.read<AttendanceBloc>().add(SearchStudent(v));
                  },
                  decoration: InputDecoration(
                    hintText: "Search student...",
                    border: OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ),

              Expanded(
                child: BlocBuilder<AttendanceBloc, AttendanceState>(
                  builder: (context, state) {
                    if (state is AttendanceLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state is AttendanceLoaded) {
                      return Column(
                        children: [
                          // Summary
                          Card(
                            elevation: 2,
                            margin: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.04, vertical: MediaQuery.of(context).size.height * 0.01),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Text(
                                          "${state.presentCount}",
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green,
                                          ),
                                        ),
                                        const Text(
                                          "Present",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    height: MediaQuery.of(context).size.height * 0.05,
                                    width: 1,
                                    color: Colors.grey[300],
                                  ),
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Text(
                                          "${state.absentCount}",
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red,
                                          ),
                                        ),
                                        const Text(
                                          "Absent",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          Expanded(
                            child: ListView.builder(
                              itemCount: state.students.length + 1,
                              itemBuilder: (context, index) {
                                if (index == state.students.length) {
                                  return state.isLoadingMore
                                      ? Padding(
                                          padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
                                          child: const Center(
                                              child:
                                                  CircularProgressIndicator()),
                                        )
                                      : TextButton(
                                          onPressed: () => context
                                              .read<AttendanceBloc>()
                                              .add(LoadMoreStudents()),
                                          child: const Text("Load More"),
                                        );
                                }

                                final student = state.students[index];

                                return Container(
                                  margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height * 0.01),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Card(
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: ListTile(
                                      contentPadding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
                                      leading: CircleAvatar(
                                        backgroundColor: student.isPresent
                                            ? Colors.green.withOpacity(0.1)
                                            : Colors.grey.withOpacity(0.1),
                                        child: Icon(
                                          student.isPresent
                                              ? Icons.check
                                              : Icons.person,
                                          color: student.isPresent
                                              ? Colors.green
                                              : Colors.grey,
                                        ),
                                      ),
                                      title: Text(
                                        student.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      subtitle: Text(
                                        student.id,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                      trailing: Switch(
                                        value: student.isPresent,
                                        activeColor: Colors.green,
                                        onChanged: (_) {
                                          context.read<AttendanceBloc>().add(
                                              ToggleAttendance(student.id));
                                        },
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    }

                    return const Center(child: Text("Error loading students"));
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
